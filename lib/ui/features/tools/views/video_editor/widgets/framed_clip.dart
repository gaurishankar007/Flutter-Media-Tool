import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_tool/domain/models/video_edit.dart';
import 'package:media_tool/ui/core/themes/app_spacing.dart';

/// [child] ([clip]'s picture) placed in the frame [edit] is saved in: zoomed,
/// cut off or with black bars. Pinching and dragging report new framing.
class const FramedClip({
  super.key,
  required final VideoEdit edit,
  required final TimelineClip clip,
  required final VoidCallback onTap,
  required final void Function({double? zoom, double? panX, double? panY}) onFramed,
  required final Widget child,

  /// Width / height as the player sees it, for files whose size is unknown.
  final double? playerRatio,
}) extends HookWidget {
  static const _defaultRatio = 16 / 9;

  @override
  Widget build(BuildContext context) {
    final startZoom = useRef<double>(1);
    final sourceRatio = clip.source.ratio ?? playerRatio ?? _defaultRatio;
    final frameRatio = edit.shape.ratio ?? edit.frameSourceOf(clip).ratio ?? sourceRatio;
    final picture = edit.pictureOf(clip, frameRatio: frameRatio, sourceRatio: sourceRatio);
    return Center(
      child: AspectRatio(
        aspectRatio: frameRatio,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final frame = constraints.biggest;
            final width = frame.width * picture.width;
            final height = frame.height * picture.height;
            // How far the picture sticks out; with nothing to move it stays centred.
            final spareX = width - frame.width;
            final spareY = height - frame.height;
            return GestureDetector(
              onTap: onTap,
              onScaleStart: (_) => startZoom.value = clip.zoom,
              onScaleUpdate: (details) {
                final moved = details.focalPointDelta;
                onFramed(
                  zoom: details.scale == 1 ? null : startZoom.value * details.scale,
                  panX: spareX > 1 ? clip.panX - 2 * moved.dx / spareX : null,
                  panY: spareY > 1 ? clip.panY - 2 * moved.dy / spareY : null,
                );
              },
              child: ClipRRect(
                borderRadius: AppRadius.mdAll,
                child: ColoredBox(
                  color: Colors.black,
                  child: OverflowBox(
                    minWidth: width,
                    maxWidth: width,
                    minHeight: height,
                    maxHeight: height,
                    alignment: Alignment(spareX > 0 ? clip.panX : 0, spareY > 0 ? clip.panY : 0),
                    child: child,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
