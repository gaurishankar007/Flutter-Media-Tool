import 'package:material_ui/material_ui.dart';
import 'package:media_tool/ui/core/themes/app_spacing.dart';
import 'package:media_tool/ui/core/themes/theme.dart';

/// The grip at one end of the selected clip; dragging it trims the clip.
/// It sits outside the clip, so even a tiny clip can be grabbed.
class const TimelineHandle({
  super.key,
  required final bool atStart,
  required final VoidCallback onDragStart,

  /// Dragged this many pixels since the last call.
  required final ValueChanged<double> onDrag,
  required final VoidCallback onDragEnd,
}) extends StatelessWidget {
  static const width = 22.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    const radius = Radius.circular(AppRadius.sm);
    return MouseRegion(
      cursor: SystemMouseCursors.resizeLeftRight,
      child: GestureDetector(
        behavior: .opaque,
        dragStartBehavior: .down,
        onHorizontalDragStart: (_) => onDragStart(),
        onHorizontalDragUpdate: (details) => onDrag(details.delta.dx),
        onHorizontalDragEnd: (_) => onDragEnd(),
        onHorizontalDragCancel: onDragEnd,
        child: Align(
          alignment: atStart ? .centerRight : .centerLeft,
          child: Container(
            width: width - AppSpacing.xs,
            decoration: BoxDecoration(
              color: colors.textPrimary,
              borderRadius: atStart
                  ? const .only(topLeft: radius, bottomLeft: radius)
                  : const .only(topRight: radius, bottomRight: radius),
            ),
            child: Center(
              child: Container(
                width: 2,
                height: AppSpacing.lg,
                decoration: BoxDecoration(color: colors.background, borderRadius: AppRadius.pill),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
