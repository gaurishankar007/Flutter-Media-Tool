import 'package:material_ui/material_ui.dart';
import 'package:media_tool/domain/models/video_edit.dart';
import 'package:media_tool/ui/core/utils/local_media.dart';
import 'package:media_tool/ui/features/tools/views/video_editor/widgets/filtered_picture.dart';
import 'package:video_player/video_player.dart';

/// [clip]'s picture filling the frame it's put in the way [edit] saves it:
/// turned, zoomed, cut off or with black bars. Its still shows while there's
/// no [controller].
class const ClipPicture({
  super.key,
  required final VideoEdit edit,
  required final TimelineClip clip,
  required final VideoPlayerController? controller,
}) extends StatelessWidget {
  static const _defaultRatio = 16 / 9;

  @override
  Widget build(BuildContext context) {
    final still = clip.source.thumbnailPath;
    final child = controller != null
        ? VideoPlayer(controller!, key: ObjectKey(controller))
        : still == null
        ? const SizedBox.expand()
        : Image(image: LocalMedia.image(still), fit: .fill, errorBuilder: (_, _, _) => const SizedBox.shrink());
    final sourceRatio = clip.turnedRatio(clip.source.ratio ?? controller?.value.aspectRatio ?? _defaultRatio);
    return LayoutBuilder(
      builder: (context, constraints) {
        final frame = constraints.biggest;
        if (frame.isEmpty) {
          return const SizedBox.shrink();
        }
        final picture = edit.pictureOf(clip, frameRatio: frame.aspectRatio, sourceRatio: sourceRatio);
        final width = frame.width * picture.width;
        final height = frame.height * picture.height;
        return ClipRect(
          child: ColoredBox(
            color: Colors.black,
            child: OverflowBox(
              minWidth: width,
              maxWidth: width,
              minHeight: height,
              maxHeight: height,
              // With nothing sticking out it stays centred.
              alignment: Alignment(width > frame.width ? clip.panX : 0, height > frame.height ? clip.panY : 0),
              // Turned first, then mirrored, like ffmpeg's filters.
              child: Transform.flip(
                flipX: clip.mirrored,
                child: RotatedBox(
                  quarterTurns: clip.quarterTurns,
                  child: FilteredPicture(filter: clip.filter, amount: clip.filterAmount, child: child),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
