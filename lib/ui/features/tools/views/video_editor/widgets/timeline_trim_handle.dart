import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_tool/domain/models/video_edit.dart';
import 'package:media_tool/ui/features/tools/hooks/editor_playback.dart';
import 'package:media_tool/ui/features/tools/providers/video_editor/video_editor_notifier.dart';
import 'package:media_tool/ui/features/tools/views/video_editor/widgets/timeline_handle.dart';

/// Trims the selected [clip] at one end. The preview shows the frame at the
/// edge while a video clip's is dragged.
class const TimelineTrimHandle({
  super.key,
  required final EditorPlayback playback,
  required final TimelineLane lane,
  required final TimelineClip clip,
  required final bool atStart,
  required final ValueNotifier<TimelineClip?> draft,
  required final double pixelsPerSecond,
}) extends HookConsumerWidget {
  /// A video's very end has no frame to show.
  static const _lastFrame = 0.05;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final edit = ref.watch(videoEditorProvider.select((state) => state.edit));
    // Where the finger wants the edge, in seconds of the source.
    final wanted = useRef<double>(0);

    void drag(double dx) {
      wanted.value += dx / pixelsPerSecond;
      final next = edit.trimmed(lane, clip, start: atStart ? wanted.value : null, end: atStart ? null : wanted.value);
      draft.value = next;
      if (lane == .video) {
        playback.previewFrame(clip, atStart ? next.start : next.end - _lastFrame);
      }
    }

    void commit() {
      final result = draft.value;
      draft.value = null;
      if (result == null) {
        return;
      }
      ref.read(videoEditorProvider.notifier).trim(result.id, start: result.start, end: result.end);
      if (lane == .video) {
        // Back on the timeline, at the edge that moved. After the frame, when
        // the player knows the new edit.
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => playback.seek(atStart ? clip.at : clip.at + result.length - _lastFrame),
        );
      }
    }

    return TimelineHandle(
      atStart: atStart,
      onDragStart: () => wanted.value = atStart ? clip.start : clip.end,
      onDrag: drag,
      onDragEnd: commit,
    );
  }
}
