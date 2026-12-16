import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_tool/core/messages/app_messages.dart';
import 'package:media_tool/ui/core/themes/app_spacing.dart';
import 'package:media_tool/ui/core/themes/theme.dart';
import 'package:media_tool/ui/features/tools/hooks/editor_playback.dart';
import 'package:media_tool/ui/features/tools/providers/video_editor/video_editor_notifier.dart';
import 'package:media_tool/ui/features/tools/views/video_editor/widgets/clip_picture.dart';
import 'package:media_tool/ui/features/tools/views/video_editor/widgets/framed_clip.dart';
import 'package:media_tool/ui/features/tools/views/video_editor/widgets/text_overlay_layer.dart';
import 'package:media_tool/ui/features/tools/views/video_editor/widgets/transition_picture.dart';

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
          final controller = playback.controller;
          final entering = playback.entering;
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
                  child: Stack(
                    fit: .expand,
                    children: [
                      if (entering == null)
                        ClipPicture(edit: playback.edit, clip: clip, controller: controller)
                      else
                        ValueListenableBuilder(
                          valueListenable: playback.position,
                          builder: (context, _, _) => TransitionPicture(
                            transition: entering.transition,
                            progress: playback.transitionProgress,
                            before: ClipPicture(edit: playback.edit, clip: clip, controller: controller),
                            after: ClipPicture(
                              edit: playback.edit,
                              clip: entering,
                              controller: playback.enteringController,
                            ),
                          ),
                        ),
                      TextOverlayLayer(playback: playback),
                    ],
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
