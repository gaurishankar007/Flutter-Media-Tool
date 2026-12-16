import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_tool/ui/core/themes/app_spacing.dart';
import 'package:media_tool/ui/core/themes/theme.dart';
import 'package:media_tool/ui/features/tools/views/video_editor/widgets/timeline_metrics.dart';

/// The line at the current position, over every lane.
class const TimelinePlayhead({
  super.key,
  required final ValueListenable<double> position,
  required final double pixelsPerSecond,
}) extends StatelessWidget {
  static const _width = 12.0;

  @override
  Widget build(BuildContext context) {
    final color = context.colors.primaryText;
    return IgnorePointer(
      child: ValueListenableBuilder(
        valueListenable: position,
        builder: (context, seconds, child) => Transform.translate(
          offset: Offset(TimelineMetrics.inset + seconds * pixelsPerSecond - _width / 2, 0),
          child: child,
        ),
        child: Align(
          alignment: .topLeft,
          child: SizedBox(
            width: _width,
            child: Column(
              children: [
                Container(
                  height: _width,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: const .vertical(bottom: .circular(AppRadius.sm), top: .circular(2)),
                  ),
                ),
                Expanded(child: Container(width: 2, color: color)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
