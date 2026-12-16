import 'package:material_ui/material_ui.dart';
import 'package:media_tool/core/utils/text_overlay_art.dart';

/// Paints a text [art], `seconds` after it came in (null: settled).
final class TextArtPainter({required final TextOverlayArt art, required final double? seconds}) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) => art.paint(canvas, seconds: seconds);

  @override
  bool shouldRepaint(TextArtPainter oldDelegate) => oldDelegate.art != art || oldDelegate.seconds != seconds;
}
