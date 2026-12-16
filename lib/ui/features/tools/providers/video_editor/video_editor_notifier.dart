import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:media_tool/core/data/states/data_state.dart';
import 'package:media_tool/core/messages/app_messages.dart';
import 'package:media_tool/core/types/types.dart';
import 'package:media_tool/domain/models/library_item.dart';
import 'package:media_tool/domain/models/local_media_info.dart';
import 'package:media_tool/domain/models/pick_source.dart';
import 'package:media_tool/domain/models/text_overlay.dart';
import 'package:media_tool/domain/models/timeline_art.dart';
import 'package:media_tool/domain/models/tool_request.dart';
import 'package:media_tool/domain/models/video_edit.dart';
import 'package:media_tool/domain/models/video_filter.dart';
import 'package:media_tool/domain/models/video_shape.dart';
import 'package:media_tool/domain/models/video_transition.dart';
import 'package:media_tool/domain/repositories/library_repository.dart';
import 'package:media_tool/domain/repositories/tool_repository.dart';
import 'package:media_tool/ui/core/providers/base/base_notifier.dart';
import 'package:uuid/uuid.dart';

part 'video_editor_state.dart';

/// The video editor's timeline: clips, added sounds, selection and undo.
/// Keep-alive, so an edit survives leaving the screen. See docs/features/tools.md.
class VideoEditorNotifier extends BaseNotifier<VideoEditorState> {
  static const _maxUndo = 50;

  late final ToolRepository _repository;

  /// Every file picked for this edit; kept until it's cleared, as undo may
  /// bring a removed clip back.
  final Map<String, LocalMediaInfo> _picked = {};

  /// Consecutive edits with the same tag (a volume drag) undo as one.
  String? _lastTag;

  /// Ids in the Library's latest emission; `null` until the first one.
  Set<String>? _libraryIds;

  @override
  VideoEditorState build() {
    _repository = GetIt.I<ToolRepository>();
    final libraryItems = GetIt.I<LibraryRepository>().watchItems().listen(_onLibraryItems);
    ref.onDispose(libraryItems.cancel);
    return const VideoEditorState();
  }

  Future<void> pickVideos(PickSource from) =>
      runFlow('editor.pickVideos', () => _add(.video, () => _repository.pick(.video, from: from, multiple: true)));

  Future<void> addLibraryVideos(List<String> ids) =>
      runFlow('editor.addLibraryVideos', () => _add(.video, () => _repository.fromLibrary(ids)));

  /// Adds one sound to [lane], at [at] seconds or the nearest free spot.
  Future<void> pickAudio(TimelineLane lane, double at) => runFlow(
    'editor.pickAudio',
    () => _add(lane, () => _repository.pick(.audio, from: .files, multiple: false), at: at),
  );

  Future<void> addLibraryAudio(TimelineLane lane, List<String> ids, double at) =>
      runFlow('editor.addLibraryAudio', () => _add(lane, () => _repository.fromLibrary(ids), at: at));

  void select(String? id) => runFlow('editor.select', () {
    _lastTag = null;
    state = state.copyWith(selectedId: () => id);
  });

  /// Cuts the selected clip in two at [at] on the timeline, or the video clip
  /// there when the selected one isn't under it.
  void split(double at) => runFlow('editor.split', () {
    final target = switch (state.selected) {
      (final lane, final clip) when clip.contains(at) => (lane, clip),
      _ => switch (state.edit.video.where((clip) => clip.contains(at)).firstOrNull) {
        final clip? => (TimelineLane.video, clip),
        null => null,
      },
    };
    if (target == null) {
      return;
    }
    final (lane, clip) = target;
    final offset = at - clip.at;
    if (offset < VideoEdit.minSeconds || clip.length - offset < VideoEdit.minSeconds) {
      return;
    }
    final first = clip.copyWith(end: clip.start + offset);
    final second = clip.copyWith(id: _newId(), start: clip.start + offset, at: at, transition: .none);
    _apply(
      state.edit.withLane(lane, [
        for (final other in state.edit.lane(lane))
          if (other.id == clip.id) ...[first, second] else other,
      ]),
      select: second.id,
    );
  });

  /// New [start] / [end] (seconds into the source) for clip [id].
  void trim(String id, {double? start, double? end}) => runFlow('editor.trim', () {
    if (state.edit.find(id) case (final lane, final clip)) {
      _apply(
        state.edit.replacing(lane, state.edit.trimmed(lane, clip, start: start, end: end)),
        select: id,
      );
    }
  });

  /// Puts sound [id] at [at] seconds, or the nearest free spot in its lane.
  void moveSound(String id, double at) => runFlow('editor.moveSound', () {
    if (state.edit.find(id) case (final lane, final clip) when lane.isAudio) {
      _apply(state.edit.replacing(lane, state.edit.placed(lane, clip, at)), select: id);
    }
  });

  /// Swaps the selected video clip with the one before ([by] -1) or after (1).
  void moveSelected(int by) => runFlow('editor.moveSelected', () {
    final clips = [...state.edit.video];
    final from = clips.indexWhere((clip) => clip.id == state.selectedId);
    final to = from + by;
    if (from < 0 || to < 0 || to >= clips.length) {
      return;
    }
    clips.insert(to, clips.removeAt(from));
    _apply(state.edit.withLane(.video, clips));
  });

  void removeSelected() => runFlow('editor.removeSelected', () {
    if (state.selected case (final lane, final clip)) {
      _apply(
        state.edit.withLane(lane, [
          for (final other in state.edit.lane(lane))
            if (other.id != clip.id) other,
        ]),
      );
    } else if (state.selectedText case final text?) {
      removeText(text.id);
    }
  });

  void setVolume(double volume) => runFlow('editor.setVolume', () {
    if (state.selected case (final lane, final clip)) {
      _apply(state.edit.replacing(lane, clip.copyWith(volume: volume.clamp(0, 1))), tag: 'volume-${clip.id}');
    }
  });

  /// Zooms video clip [id] and picks the part that shows.
  void frameClip(String id, {double? zoom, double? panX, double? panY}) => runFlow('editor.frameClip', () {
    if (state.edit.find(id) case (.video, final clip)) {
      final framed = clip.copyWith(
        zoom: zoom?.clamp(1, TimelineClip.maxZoom),
        panX: panX?.clamp(-1, 1),
        panY: panY?.clamp(-1, 1),
      );
      _apply(state.edit.replacing(.video, framed), tag: 'frame-$id');
    }
  });

  /// Turns the selected video clip [quarterTurns] clockwise (negative: the other way).
  void rotateSelected(int quarterTurns) =>
      runFlow('editor.rotateSelected', () => _changePicture((clip) => clip.turned(quarterTurns)));

  void flipSelectedHorizontally() =>
      runFlow('editor.flipSelectedHorizontally', () => _changePicture((clip) => clip.flippedHorizontally));

  void flipSelectedVertically() =>
      runFlow('editor.flipSelectedVertically', () => _changePicture((clip) => clip.flippedVertically));

  /// How video clip [id] comes in after the one before it.
  void setTransition(String id, {VideoTransition? transition, double? seconds}) => runFlow('editor.setTransition', () {
    if (state.edit.find(id) case (.video, final clip)) {
      final changed = clip.copyWith(
        transition: transition,
        transitionSeconds: seconds?.clamp(VideoTransition.minSeconds, VideoTransition.maxSeconds),
      );
      _apply(state.edit.replacing(.video, changed), tag: seconds == null ? null : 'transition-$id');
    }
  });

  /// Joins every video clip the way [id] comes in.
  void useTransitionEverywhere(String id) => runFlow('editor.useTransitionEverywhere', () {
    if (state.edit.find(id) case (.video, final clip)) {
      _apply(
        state.edit.withLane(.video, [
          for (final (index, other) in state.edit.video.indexed)
            if (index == 0)
              other
            else
              other.copyWith(transition: clip.transition, transitionSeconds: clip.transitionSeconds),
        ]),
      );
    }
  });

  void setFilter(String id, {VideoFilter? filter, double? amount}) => runFlow('editor.setFilter', () {
    if (state.edit.find(id) case (.video, final clip)) {
      final changed = clip.copyWith(
        filter: filter,
        filterAmount: amount == null ? null : VideoFilter.clampAmount(amount),
      );
      _apply(state.edit.replacing(.video, changed), tag: amount == null ? null : 'filter-$id');
    }
  });

  /// Gives every video clip the colours of [id].
  void useFilterEverywhere(String id) => runFlow('editor.useFilterEverywhere', () {
    if (state.edit.find(id) case (.video, final clip)) {
      _apply(
        state.edit.withLane(.video, [
          for (final other in state.edit.video) other.copyWith(filter: clip.filter, filterAmount: clip.filterAmount),
        ]),
      );
    }
  });

  /// Adds a text at [at] seconds and selects it. Returns its id.
  String addText(TextKind kind, double at) => runFlow('editor.addText', () {
    // At the very end it would hardly show.
    final start = math.max<double>(0, math.min(at, state.edit.videoSeconds - 1));
    final text = TextOverlay.of(kind, id: _newId(), text: ToolsMessages.textSample(kind), at: start);
    _apply(state.edit.copyWith(texts: [...state.edit.texts, text]), select: text.id);
    return text.id;
  });

  /// [tag] joins continuous changes (typing, dragging) into one undo step.
  void changeText(String id, TextOverlay Function(TextOverlay text) change, {String? tag}) =>
      runFlow('editor.changeText', () {
        TextOverlay limited(TextOverlay text) => text.copyWith(
          at: math.max(0, text.at),
          length: math.max(TextOverlay.minSeconds, text.length),
          size: text.size.clamp(TextOverlay.minSize, TextOverlay.maxSize),
          x: text.x.clamp(0, 1),
          y: text.y.clamp(0, 1),
        );
        _apply(
          state.edit.copyWith(
            texts: [
              for (final text in state.edit.texts)
                if (text.id == id) limited(change(text)) else text,
            ],
          ),
          tag: tag == null ? null : 'text-$tag-$id',
        );
      });

  /// Drops text [id] if nothing was typed.
  void removeBlankText(String id) {
    if (state.edit.texts.any((text) => text.id == id && text.isBlank)) {
      removeText(id);
    }
  }

  void removeText(String id) => runFlow(
    'editor.removeText',
    () => _apply(
      state.edit.copyWith(
        texts: [
          for (final text in state.edit.texts)
            if (text.id != id) text,
        ],
      ),
    ),
  );

  void setShape(VideoShape shape) => runFlow('editor.setShape', () => _apply(state.edit.copyWith(shape: shape)));

  void setFills({required bool fills}) => runFlow('editor.setFills', () => _apply(state.edit.copyWith(fills: fills)));

  /// Removes the selected clip's sound, or brings it back.
  void toggleSelectedSound() => runFlow('editor.toggleSelectedSound', () {
    if (state.selected case (final lane, final clip)) {
      _apply(state.edit.replacing(lane, clip.copyWith(volume: clip.volume > 0 ? 0 : 1)));
    }
  });

  /// Turns a whole lane's sound off or on ([TimelineLane.video]: the videos' own).
  void toggleLane(TimelineLane lane) => runFlow('editor.toggleLane', () {
    final muted = {...state.edit.muted};
    if (!muted.remove(lane)) {
      muted.add(lane);
    }
    _apply(state.edit.copyWith(muted: muted));
  });

  void setSeparate({required bool separate}) =>
      runFlow('editor.setSeparate', () => state = state.copyWith(edit: state.edit.copyWith(separate: separate)));

  void setExact({required bool exact}) =>
      runFlow('editor.setExact', () => state = state.copyWith(edit: state.edit.copyWith(exact: exact)));

  void undo() => runFlow('editor.undo', () {
    if (state.undo.lastOrNull case final previous?) {
      _lastTag = null;
      state = state.copyWith(edit: previous, undo: [...state.undo]..removeLast(), redo: [...state.redo, state.edit]);
    }
  });

  void redo() => runFlow('editor.redo', () {
    if (state.redo.lastOrNull case final next?) {
      _lastTag = null;
      state = state.copyWith(edit: next, redo: [...state.redo]..removeLast(), undo: [...state.undo, state.edit]);
    }
  });

  /// Forgets the edit and deletes the picked files' working copies.
  Future<void> clear() => runFlow('editor.clear', () async {
    final picked = [..._picked.values];
    _picked.clear();
    _lastTag = null;
    state = const VideoEditorState();
    await _repository.discard(picked);
  });

  Future<void> _add(TimelineLane lane, FutureList<LocalMediaInfo> Function() read, {double at = 0}) async {
    if (state.isReading) {
      return;
    }
    state = state.copyWith(status: .loading);
    final result = await read();
    if (!ref.mounted) {
      return;
    }
    if (result case SuccessState(:final data?)) {
      final usable = [
        for (final source in data)
          if ((source.durationSeconds ?? 0) >= VideoEdit.minSeconds) source,
      ];
      state = state.copyWith(
        status: .loaded,
        message: data.isNotEmpty && usable.isEmpty ? trackError(_unusable(lane)) : null,
      );
      if (usable.isEmpty) {
        return;
      }
      var edit = state.edit;
      String? last;
      for (final source in usable) {
        _picked[source.path] = source;
        final clip = TimelineClip(id: _newId(), source: source, start: 0, end: source.durationSeconds!);
        last = clip.id;
        edit = edit.withLane(lane, [...edit.lane(lane), if (lane.isAudio) edit.placed(lane, clip, at) else clip]);
      }
      _apply(edit, select: last);
      for (final source in usable) {
        await _loadArt(source);
      }
    } else {
      state = state.copyWith(status: .loaded, message: trackFailure(result));
    }
  }

  Future<void> _loadArt(LocalMediaInfo source) async {
    if (!ref.mounted || state.art.containsKey(source.path) || !_picked.containsKey(source.path)) {
      return;
    }
    final result = await _repository.timelineArt(source);
    // The clips stay plain without it; nothing to tell the user.
    if (result case SuccessState(:final data?) when ref.mounted && _picked.containsKey(source.path)) {
      state = state.copyWith(art: {...state.art, source.path: data});
    }
  }

  void _changePicture(TimelineClip Function(TimelineClip clip) change) {
    if (state.selected case (.video, final clip)) {
      _apply(state.edit.replacing(.video, change(clip)));
    }
  }

  void _apply(VideoEdit edit, {String? select, String? tag}) {
    if (edit == state.edit) {
      return;
    }
    final joinsLast = tag != null && tag == _lastTag;
    _lastTag = tag;
    // The first videos are the starting point: undo never empties the editor.
    final isFirst = state.isEmpty && state.undo.isEmpty;
    final undo = joinsLast || isFirst ? state.undo : [...state.undo, state.edit];
    state = state.copyWith(
      edit: edit,
      selectedId: select == null ? null : () => select,
      undo: undo.length > _maxUndo ? undo.sublist(undo.length - _maxUndo) : undo,
      redo: const [],
    );
  }

  /// Clips whose Library item is deleted leave the timeline and its history,
  /// so an export never reads a file that's gone.
  void _onLibraryItems(DataState<List<LibraryItem>> result) => runFlow('editor.syncLibrary', () {
    if (result case SuccessState(:final data?)) {
      final previous = _libraryIds;
      final current = {for (final item in data) item.id};
      _libraryIds = current;
      if (previous == null || !ref.mounted) {
        return;
      }
      bool removed(LocalMediaInfo source) =>
          source.libraryItemId != null &&
          previous.contains(source.libraryItemId) &&
          !current.contains(source.libraryItemId);
      if (!_picked.values.any(removed)) {
        return;
      }
      _picked.removeWhere((_, source) => removed(source));
      VideoEdit cleaned(VideoEdit edit) => TimelineLane.values.fold(
        edit,
        (edit, lane) => edit.withLane(lane, [...edit.lane(lane).where((clip) => !removed(clip.source))]),
      );
      _lastTag = null;
      state = state.copyWith(edit: cleaned(state.edit), undo: const [], redo: const []);
    }
  });

  static String _newId() => const Uuid().v4();

  static String _unusable(TimelineLane lane) =>
      lane.isAudio ? ToolsMessages.wrongTypeAudio : ToolsMessages.wrongTypeVideo;
}

final videoEditorProvider = NotifierProvider(VideoEditorNotifier.new);
