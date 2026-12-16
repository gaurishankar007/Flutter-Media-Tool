import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_tool/core/utils/text_overlay_art.dart';
import 'package:media_tool/domain/models/text_overlay.dart';
import 'package:media_tool/ui/core/themes/app_spacing.dart';
import 'package:media_tool/ui/core/themes/theme.dart';
import 'package:media_tool/ui/features/tools/providers/video_editor/video_editor_notifier.dart';
import 'package:media_tool/ui/features/tools/views/video_editor/widgets/text_art_painter.dart';

/// One text on the preview: tap selects it, dragging moves it and pinching
/// resizes it. [seconds] since it came in; null shows it settled.
class const TextOverlayView({
  super.key,
  required final TextOverlay text,
  required final Size frame,
  required final double length,
  required final double? seconds,
  required final bool selected,
}) extends HookConsumerWidget {
  /// Small texts still get an area that's easy to grab.
  static const _touch = 12.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(videoEditorProvider.notifier);
    final art = useMemoized(() => TextOverlayArt(text, frame: frame, length: length), [text, frame, length]);
    useEffect(() => art.dispose, [art]);
    final startSize = useRef<double>(0);
    // Where the finger wants the middle: the text itself stops at the edges.
    final center = useRef(Offset.zero);

    return Stack(
      fit: .expand,
      children: [
        IgnorePointer(
          child: CustomPaint(
            painter: TextArtPainter(art: art, seconds: seconds),
          ),
        ),
        Positioned.fromRect(
          rect: art.rect.inflate(_touch),
          child: Semantics(
            button: true,
            selected: selected,
            label: text.text,
            child: GestureDetector(
              behavior: .opaque,
              onTap: () => notifier.select(text.id),
              onScaleStart: (_) {
                notifier.select(text.id);
                startSize.value = text.size;
                center.value = art.rect.center;
              },
              onScaleUpdate: (details) {
                center.value += details.focalPointDelta;
                notifier.changeText(
                  text.id,
                  (text) => text.copyWith(
                    x: center.value.dx / frame.width,
                    y: center.value.dy / frame.height,
                    size: details.scale == 1 ? null : startSize.value * details.scale,
                  ),
                  tag: 'place',
                );
              },
              child: selected
                  ? DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: AppRadius.smAll,
                        border: .all(color: context.colors.primaryText, width: 1.5),
                      ),
                    )
                  : null,
            ),
          ),
        ),
      ],
    );
  }
}
