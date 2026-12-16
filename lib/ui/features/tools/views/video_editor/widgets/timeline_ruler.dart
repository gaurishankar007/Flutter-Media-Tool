import 'package:material_ui/material_ui.dart';
import 'package:media_tool/core/utils/format_utils.dart';
import 'package:media_tool/ui/core/themes/theme.dart';
import 'package:media_tool/ui/features/tools/views/video_editor/widgets/timeline_metrics.dart';

/// The times above the lanes. Tap or drag to move the playhead there.
class const TimelineRuler({
  super.key,
  required final double pixelsPerSecond,
  required final ValueChanged<double> onSeek,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    void seek(Offset position) => onSeek((position.dx - TimelineMetrics.inset) / pixelsPerSecond);
    return GestureDetector(
      behavior: .opaque,
      onTapDown: (details) => seek(details.localPosition),
      onHorizontalDragUpdate: (details) => seek(details.localPosition),
      child: CustomPaint(
        size: .infinite,
        painter: _RulerPainter(
          pixelsPerSecond: pixelsPerSecond,
          style: context.text.caption.copyWith(color: context.colors.textMuted),
          color: context.colors.outline,
        ),
      ),
    );
  }
}

final class _RulerPainter({
  required final double _pixelsPerSecond,
  required final TextStyle _style,
  required final Color _color,
}) extends CustomPainter {
  static const _minLabelGap = 72.0;
  static const _steps = [1, 2, 5, 10, 15, 30, 60, 120, 300, 600, 1200, 1800, 3600];

  @override
  void paint(Canvas canvas, Size size) {
    final step = _steps.firstWhere((step) => step * _pixelsPerSecond >= _minLabelGap, orElse: () => _steps.last);
    final gap = step * _pixelsPerSecond;
    final visible = canvas.getLocalClipBounds();
    final paint = Paint()..color = _color;
    final first = ((visible.left - TimelineMetrics.inset) / gap).floor().clamp(0, 1 << 30);
    for (var index = first; ; index++) {
      final x = TimelineMetrics.inset + index * gap;
      if (x > size.width || x > visible.right) {
        break;
      }
      canvas.drawRect(Rect.fromLTWH(x, size.height - 8, 1, 8), paint);
      TextPainter(
          text: TextSpan(text: FormatUtils.duration(index * step), style: _style),
          textDirection: .ltr,
        )
        ..layout()
        ..paint(canvas, Offset(x + 4, 4));
    }
  }

  @override
  bool shouldRepaint(_RulerPainter old) =>
      old._pixelsPerSecond != _pixelsPerSecond || old._style != _style || old._color != _color;
}
