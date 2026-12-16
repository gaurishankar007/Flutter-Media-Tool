import 'package:material_ui/material_ui.dart';
import 'package:media_tool/ui/core/themes/app_spacing.dart';
import 'package:media_tool/ui/core/themes/theme.dart';

/// A lane's icon and, on wide screens, its name. With [onPressed] it turns the
/// lane's sound off and on; [label] says which to screen readers.
class const TimelineLaneHeader({
  super.key,
  required final IconData icon,
  required final String name,
  required final String label,
  required final bool compact,
  final bool off = false,
  final VoidCallback? onPressed,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final foreground = off ? colors.textMuted : colors.textSecondary;
    return Tooltip(
      message: label,
      child: Semantics(
        button: onPressed != null,
        label: label,
        excludeSemantics: true,
        child: InkWell(
          onTap: onPressed,
          borderRadius: AppRadius.smAll,
          child: Padding(
            padding: const .symmetric(horizontal: AppSpacing.sm),
            child: Row(
              mainAxisAlignment: compact ? .center : .start,
              spacing: AppSpacing.sm,
              children: [
                Icon(icon, size: 20, color: off ? colors.error : foreground),
                if (!compact)
                  Expanded(
                    child: Text(
                      name,
                      maxLines: 1,
                      overflow: .ellipsis,
                      style: context.text.label.copyWith(color: foreground),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
