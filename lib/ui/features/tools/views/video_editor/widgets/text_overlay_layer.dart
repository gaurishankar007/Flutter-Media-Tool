import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_tool/ui/features/tools/hooks/editor_playback.dart';
import 'package:media_tool/ui/features/tools/providers/video_editor/video_editor_notifier.dart';
import 'package:media_tool/ui/features/tools/views/video_editor/widgets/text_overlay_view.dart';

/// The texts under the playhead, over the frame they're saved in.
class const TextOverlayLayer({super.key, required final EditorPlayback playback}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (edit, selectedId) = ref.watch(videoEditorProvider.select((state) => (state.edit, state.selectedId)));
    final texts = edit.shownTexts;
    if (texts.isEmpty) {
      return const SizedBox.shrink();
    }
    return LayoutBuilder(
      builder: (context, constraints) => ValueListenableBuilder(
        valueListenable: playback.position,
        builder: (context, position, _) => Stack(
          fit: .expand,
          children: [
            for (final text in texts)
              if (edit.spanOf(text) case (:final from, :final to) when position >= from && position <= to)
                TextOverlayView(
                  key: ValueKey(text.id),
                  text: text,
                  frame: constraints.biggest,
                  length: to - from,
                  // While it's edited it stays in full view.
                  seconds: text.id == selectedId && !playback.isPlaying ? null : position - from,
                  selected: text.id == selectedId && !playback.isPlaying,
                ),
          ],
        ),
      ),
    );
  }
}
