import 'package:material_ui/material_ui.dart';
import 'package:media_tool/domain/models/text_overlay.dart';
import 'package:media_tool/ui/core/themes/app_spacing.dart';
import 'package:media_tool/ui/core/themes/theme.dart';

/// One text on the timeline's text lane. Draggable when [onDragStart] is given.
class const TimelineTextTile({
  super.key,
  required final TextOverlay text,
  required final bool selected,

  /// Tapped, this many pixels from its left edge.
  required final ValueChanged<double> onTap,
  required final VoidCallback? onDragStart,

  /// Dragged this many pixels since the last call.
  required final ValueChanged<double> onDrag,
  required final VoidCallback onDragEnd,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final drags = onDragStart != null;
    return Semantics(
      button: true,
      selected: selected,
      label: text.text,
      excludeSemantics: true,
      child: MouseRegion(
        cursor: drags ? SystemMouseCursors.grab : MouseCursor.defer,
        child: GestureDetector(
          dragStartBehavior: .down,
          onTapUp: (details) => onTap(details.localPosition.dx),
          onHorizontalDragStart: drags ? (_) => onDragStart!() : null,
          onHorizontalDragUpdate: drags ? (details) => onDrag(details.delta.dx) : null,
          onHorizontalDragEnd: drags ? (_) => onDragEnd() : null,
          onHorizontalDragCancel: drags ? onDragEnd : null,
          child: Container(
            alignment: .centerLeft,
            padding: const .symmetric(horizontal: AppSpacing.xs),
            clipBehavior: .antiAlias,
            decoration: BoxDecoration(
              color: colors.primary.withValues(alpha: 0.32),
              borderRadius: AppRadius.smAll,
              border: .all(color: selected ? colors.textPrimary : colors.background, width: selected ? 2 : 1),
            ),
            child: Text(
              text.text.replaceAll('\n', ' '),
              maxLines: 1,
              overflow: .clip,
              softWrap: false,
              style: context.text.caption.copyWith(color: colors.textPrimary),
            ),
          ),
        ),
      ),
    );
  }
}
