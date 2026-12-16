import 'dart:math' as math;

import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_tool/core/messages/app_messages.dart';
import 'package:media_tool/domain/models/text_overlay.dart';
import 'package:media_tool/domain/models/video_edit.dart';
import 'package:media_tool/ui/core/themes/app_spacing.dart';
import 'package:media_tool/ui/core/ui/base/sheets/app_bottom_sheet.dart';
import 'package:media_tool/ui/features/tools/hooks/editor_playback.dart';
import 'package:media_tool/ui/features/tools/providers/video_editor/video_editor_notifier.dart';
import 'package:media_tool/ui/features/tools/views/video_editor/widgets/editor_filter_sheet.dart';
import 'package:media_tool/ui/features/tools/views/video_editor/widgets/editor_frame_sheet.dart';
import 'package:media_tool/ui/features/tools/views/video_editor/widgets/editor_pick.dart';
import 'package:media_tool/ui/features/tools/views/video_editor/widgets/editor_text_sheet.dart';
import 'package:media_tool/ui/features/tools/views/video_editor/widgets/editor_transition_sheet.dart';
import 'package:media_tool/ui/features/tools/widgets/editor_tool_button.dart';

/// Every editing tool: one scrolling row, or several rows when it [wraps]
/// (the side panel). Those that need a clip wait for a selection.
class const EditorToolbar({super.key, required final EditorPlayback playback, final bool wraps = false})
    extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(videoEditorProvider);
    final notifier = ref.read(videoEditorProvider.notifier);
    final reading = state.isReading;
    final (lane, clip) = state.selected ?? (null, null);
    final text = state.selectedText;
    final index = lane == .video ? state.edit.video.indexWhere((other) => other.id == clip?.id) : -1;
    final hasSound = clip != null && clip.source.hasAudio && !state.edit.muted.contains(lane);

    /// Trims [clip] (or [text]) to the playhead, which then stays on the new edge.
    void trimHere({required bool start}) {
      final position = playback.position.value;
      if (text != null && !text.wholeVideo) {
        notifier.changeText(
          text.id,
          (text) => start
              ? text.copyWith(
                  at: math.min(position, text.endsAt - TextOverlay.minSeconds),
                  length: text.endsAt - position,
                )
              : text.copyWith(length: position - text.at),
        );
        return;
      }
      if (clip == null || !clip.contains(position)) {
        return;
      }
      final at = clip.start + position - clip.at;
      notifier.trim(clip.id, start: start ? at : null, end: start ? null : at);
      if (start && lane == TimelineLane.video) {
        playback.seek(clip.at);
      }
    }

    /// The clip after the join that's meant: the selected clip's start (the
    /// first clip: its end), else the join nearest to the playhead.
    String joinHere() {
      final clips = state.edit.video;
      if (index >= 0) {
        return clips[index == 0 ? 1 : index].id;
      }
      final position = playback.position.value;
      return clips.skip(1).reduce((a, b) => (a.at - position).abs() <= (b.at - position).abs() ? a : b).id;
    }

    /// The selected clip, else the one under the playhead.
    String clipHere() {
      final clips = state.edit.video;
      return index >= 0
          ? clips[index].id
          : clips.lastWhere((clip) => clip.at <= playback.position.value, orElse: () => clips.first).id;
    }

    final canTrim = clip != null || (text != null && !text.wholeVideo);

    final tools = [
      EditorToolButton(
        icon: Symbols.video_call_rounded,
        label: ToolsMessages.addVideo,
        onPressed: reading ? null : () => showAddVideoSheet(context, ref),
      ),
      EditorToolButton(
        icon: Symbols.music_note_add_rounded,
        label: ToolsMessages.addAudio,
        onPressed: reading || state.isEmpty
            ? null
            : () => showAddAudioSheet(context, ref, lane: state.audioTarget, at: playback.position.value),
      ),
      EditorToolButton(
        icon: Symbols.title_rounded,
        label: ToolsMessages.addText,
        onPressed: state.isEmpty ? null : () => showAddTextSheet(context, ref, playback: playback),
      ),
      EditorToolButton(
        icon: Symbols.aspect_ratio_rounded,
        label: ToolsMessages.frame,
        onPressed: state.isEmpty ? null : () => showAppBottomSheet<void>(context, child: const EditorFrameSheet()),
      ),
      EditorToolButton(
        icon: Symbols.photo_filter_rounded,
        label: ToolsMessages.filter,
        onPressed: state.edit.video.isEmpty ? null : () => showFilterSheet(context, clipId: clipHere()),
      ),
      EditorToolButton(
        icon: Symbols.transition_fade_rounded,
        label: ToolsMessages.transition,
        onPressed: state.edit.video.length < 2
            ? null
            : () => showTransitionSheet(context, playback: playback, clipId: joinHere()),
      ),
      EditorToolButton(
        icon: Symbols.split_scene_rounded,
        label: ToolsMessages.splitClip,
        onPressed: state.isEmpty ? null : () => notifier.split(playback.position.value),
      ),
      EditorToolButton(
        icon: Symbols.first_page_rounded,
        label: ToolsMessages.startHere,
        onPressed: canTrim ? () => trimHere(start: true) : null,
      ),
      EditorToolButton(
        icon: Symbols.last_page_rounded,
        label: ToolsMessages.endHere,
        onPressed: canTrim ? () => trimHere(start: false) : null,
      ),
      EditorToolButton(
        icon: Symbols.rotate_left_rounded,
        label: ToolsMessages.rotateLeft,
        onPressed: index >= 0 ? () => notifier.rotateSelected(-1) : null,
      ),
      EditorToolButton(
        icon: Symbols.rotate_right_rounded,
        label: ToolsMessages.rotateRight,
        onPressed: index >= 0 ? () => notifier.rotateSelected(1) : null,
      ),
      EditorToolButton(
        icon: Symbols.flip_rounded,
        label: ToolsMessages.mirrorClip,
        onPressed: index >= 0 ? notifier.flipSelectedHorizontally : null,
      ),
      EditorToolButton(
        icon: Symbols.swap_vert_rounded,
        label: ToolsMessages.flipClip,
        onPressed: index >= 0 ? notifier.flipSelectedVertically : null,
      ),
      EditorToolButton(
        icon: (clip?.volume ?? 1) > 0 ? Symbols.volume_off_rounded : Symbols.volume_up_rounded,
        label: (clip?.volume ?? 1) > 0 ? ToolsMessages.removeSound : ToolsMessages.restoreSound,
        onPressed: hasSound ? notifier.toggleSelectedSound : null,
      ),
      EditorToolButton(
        icon: Symbols.arrow_back_rounded,
        label: ToolsMessages.moveLeft,
        onPressed: index > 0 ? () => notifier.moveSelected(-1) : null,
      ),
      EditorToolButton(
        icon: Symbols.arrow_forward_rounded,
        label: ToolsMessages.moveRight,
        onPressed: index >= 0 && index < state.edit.video.length - 1 ? () => notifier.moveSelected(1) : null,
      ),
      EditorToolButton(
        icon: Symbols.delete_rounded,
        label: CommonMessages.delete,
        destructive: true,
        onPressed: clip == null && text == null ? null : notifier.removeSelected,
      ),
    ];
    if (wraps) {
      return Wrap(runSpacing: AppSpacing.xs, children: tools);
    }
    return SingleChildScrollView(
      scrollDirection: .horizontal,
      padding: const .symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
      child: Row(children: tools),
    );
  }
}
