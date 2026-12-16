import 'package:material_ui/material_ui.dart';
import 'package:media_tool/ui/core/themes/app_spacing.dart';
import 'package:media_tool/ui/core/themes/theme.dart';

/// One editing tool: its icon over its name.
class const EditorToolButton({
  super.key,
  required final IconData icon,
  required final String label,
  required final VoidCallback? onPressed,
  final bool destructive = false,
}) extends StatelessWidget {
  static const width = 84.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final foreground = switch ((onPressed, destructive)) {
      (null, _) => colors.textMuted,
      (_, true) => colors.error,
      _ => colors.textPrimary,
    };
    return Semantics(
      button: true,
      enabled: onPressed != null,
      child: InkWell(
        onTap: onPressed,
        borderRadius: AppRadius.mdAll,
        child: Container(
          width: width,
          padding: const .symmetric(horizontal: AppSpacing.xs, vertical: AppSpacing.sm),
          child: Column(
            mainAxisSize: .min,
            spacing: AppSpacing.xs,
            children: [
              Icon(icon, size: 24, color: foreground),
              Text(
                label,
                maxLines: 1,
                overflow: .ellipsis,
                textAlign: .center,
                style: context.text.caption.copyWith(color: foreground),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
