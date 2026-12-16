import 'dart:math' as math;

import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_tool/domain/models/video_edit.dart';
import 'package:media_tool/ui/core/themes/theme.dart';
import 'package:media_tool/ui/features/tools/hooks/editor_playback.dart';
import 'package:media_tool/ui/features/tools/providers/video_editor/video_editor_notifier.dart';
import 'package:media_tool/ui/features/tools/views/video_editor/widgets/timeline_clip_tile.dart';

/// A clip's sound on its lane. Once selected, an added sound can be dragged
/// along the lane; it sticks to clip edges and the playhead.
class const TimelineSoundClip({
  super.key,
  required final EditorPlayback playback,
  required final TimelineLane lane,
  required final TimelineClip clip,
  required final ValueNotifier<TimelineClip?> draft,
  required final double pixelsPerSecond,
  required final ValueChanged<double> onTap,
}) extends HookConsumerWidget {
  static const _snapDistance = 8.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(videoEditorProvider);
    final edit = state.edit;
    final selected = clip.id == state.selectedId;
    final shown = draft.value?.id == clip.id ? draft.value! : clip;
    // Where the finger wants the clip, before limits and snapping.
    final wanted = useRef<double>(0);

    double snapped(double at) {
      final edges = [0, playback.position.value, edit.videoSeconds, for (final other in edit.video) other.at];
      final offsets = [
        for (final edge in edges) ...[edge - at, edge - at - clip.length],
      ];
      final nearest = offsets.reduce((a, b) => a.abs() <= b.abs() ? a : b);
      return nearest.abs() * pixelsPerSecond <= _snapDistance ? math.max(0, at + nearest) : at;
    }

    void commit() {
      final result = draft.value;
      draft.value = null;
      if (result != null) {
        ref.read(videoEditorProvider.notifier).moveSound(result.id, result.at);
      }
    }

    final tile = TimelineClipTile(
      clip: shown,
      artPath: state.art[clip.source.path]?.waveformPath,
      showsSound: true,
      selected: selected,
      silent: edit.volumeOf(lane, clip) == 0,
      color: lane.isAudio ? context.colors.secondary : context.colors.primaryText,
      title: lane.isAudio ? clip.source.title : null,
      onTap: onTap,
    );
    if (!lane.isAudio || !selected) {
      return tile;
    }
    return MouseRegion(
      cursor: SystemMouseCursors.grab,
      child: GestureDetector(
        dragStartBehavior: .down,
        onHorizontalDragStart: (_) => wanted.value = clip.at,
        onHorizontalDragUpdate: (details) {
          wanted.value += details.delta.dx / pixelsPerSecond;
          draft.value = edit.placed(lane, clip, snapped(wanted.value));
        },
        onHorizontalDragEnd: (_) => commit(),
        onHorizontalDragCancel: commit,
        child: tile,
      ),
    );
  }
}
