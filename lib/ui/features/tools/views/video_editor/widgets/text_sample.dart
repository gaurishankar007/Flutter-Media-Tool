import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_tool/core/utils/text_overlay_art.dart';
import 'package:media_tool/domain/models/text_overlay.dart';
import 'package:media_tool/ui/core/themes/app_gradients.dart';
import 'package:media_tool/ui/core/themes/app_spacing.dart';
import 'package:media_tool/ui/features/tools/views/video_editor/widgets/text_art_painter.dart';

/// How [text] looks and moves, over and over: its sheet covers the preview.
class const TextSample({super.key, required final TextOverlay text}) extends HookWidget {
  static const _height = 96.0;

  /// Its letters' size here, as a part of the height.
  static const _size = 0.28;
  static const _length = Duration(milliseconds: 2500);

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    final clock = useAnimationController(duration: _length);
    useEffect(() {
      if (still) {
        clock.stop();
      } else {
        clock.repeat();
      }
      return null;
    }, [text.motion, still]);

    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: AppRadius.mdAll,
        child: DecoratedBox(
          decoration: const BoxDecoration(gradient: AppGradients.brand),
          child: SizedBox(
            height: _height,
            child: LayoutBuilder(
              builder: (context, constraints) => HookBuilder(
                builder: (context) {
                  final frame = constraints.biggest;
                  final seconds = _length.inMilliseconds / 1000;
                  final art = useMemoized(
                    () => TextOverlayArt(
                      text.copyWith(size: _size, x: 0.5, y: 0.5),
                      frame: frame,
                      length: seconds,
                    ),
                    [text, frame],
                  );
                  useEffect(() => art.dispose, [art]);
                  return AnimatedBuilder(
                    animation: clock,
                    builder: (context, _) => CustomPaint(
                      painter: TextArtPainter(art: art, seconds: still ? null : clock.value * seconds),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
