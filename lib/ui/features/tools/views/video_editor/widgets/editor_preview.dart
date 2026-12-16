import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_tool/core/messages/app_messages.dart';
import 'package:media_tool/ui/core/themes/app_spacing.dart';
import 'package:media_tool/ui/core/themes/theme.dart';
import 'package:media_tool/ui/core/utils/local_media.dart';
import 'package:media_tool/ui/features/tools/hooks/editor_playback.dart';
import 'package:media_tool/ui/features/tools/providers/video_editor/video_editor_notifier.dart';
import 'package:media_tool/ui/features/tools/views/video_editor/widgets/framed_clip.dart';
import 'package:video_player/video_player.dart';

/// The frame under the playhead, in the shape it's saved in; tap plays or
/// pauses, pinch zooms its clip and dragging moves what shows. While a clip loads, or
/// when this device can't play it, its still shows instead.
class const EditorPreview({super.key, required final EditorPlayback playback}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    return Padding(
      padding: const .symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
      child: ListenableBuilder(
        listenable: playback,
        builder: (context, _) {
          final clip = playback.clip;
          final source = clip?.source;
          final controller = playback.controller;
          final still = source?.thumbnailPath;
          return Stack(
            alignment: .center,
            fit: .expand,
            children: [
              // A clip that was just removed shows until the next one is ready.
              if (clip != null && playback.edit.video.isNotEmpty)
                FramedClip(
                  edit: playback.edit,
                  clip: clip,
                  playerRatio: controller?.value.aspectRatio,
                  onTap: playback.toggle,
                  onFramed: ({zoom, panX, panY}) =>
                      ref.read(videoEditorProvider.notifier).frameClip(clip.id, zoom: zoom, panX: panX, panY: panY),
                  child: controller != null
                      ? VideoPlayer(controller, key: ObjectKey(controller))
                      : still == null
                      ? const SizedBox.expand()
                      : Image(
                          image: LocalMedia.image(still),
                          fit: .fill,
                          errorBuilder: (_, _, _) => const SizedBox.shrink(),
                        ),
                ),
              if (playback.failed)
                Align(
                  alignment: .bottomCenter,
                  child: Container(
                    margin: const .all(AppSpacing.sm),
                    padding: const .symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
                    decoration: BoxDecoration(color: colors.surfaceRaised, borderRadius: AppRadius.smAll),
                    child: Text(ToolsMessages.noEditorPreview, textAlign: .center, style: context.text.label),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
