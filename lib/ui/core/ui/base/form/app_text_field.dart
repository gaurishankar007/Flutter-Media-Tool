import 'package:material_ui/material_ui.dart';
import 'package:media_tool/ui/core/themes/app_spacing.dart';
import 'package:media_tool/ui/core/themes/theme.dart';

/// A text field on a raised, rounded surface (passwords, page ranges). Grows
/// up to [maxLines]; one line by default.
class const AppTextField({
  super.key,
  required final String hint,
  required final ValueChanged<String> onChanged,
  final String? initialValue,
  final IconData? icon,
  final bool obscure = false,
  final TextInputType? keyboardType,
  final int maxLines = 1,

  /// Focused at once with everything selected, so typing replaces it.
  final bool replaces = false,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      constraints: const BoxConstraints(minHeight: 48),
      padding: const .symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
      decoration: BoxDecoration(
        color: colors.surfaceRaised,
        borderRadius: AppRadius.mdAll,
        border: .all(color: colors.outline),
      ),
      child: Row(
        spacing: AppSpacing.sm,
        children: [
          if (icon != null) Icon(icon, size: 20, color: colors.textMuted),
          Expanded(
            child: TextFormField(
              initialValue: initialValue,
              onChanged: onChanged,
              obscureText: obscure,
              autocorrect: !obscure,
              enableSuggestions: !obscure,
              keyboardType: keyboardType,
              minLines: 1,
              maxLines: maxLines,
              autofocus: replaces,
              selectAllOnFocus: replaces,
              style: context.text.body,
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: context.text.body.copyWith(color: colors.textMuted),
                border: .none,
                isCollapsed: true,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
