import 'package:material_ui/material_ui.dart';
import 'package:media_tool/ui/core/themes/app_spacing.dart';
import 'package:media_tool/ui/core/themes/theme.dart';
import 'package:media_tool/ui/core/ui/base/cards/app_card.dart';
import 'package:media_tool/ui/core/ui/base/icons/gradient_icon_tile.dart';

/// One tool in the hub grid: its icon, name and what it does in a few words.
class const ToolGridTile({
  super.key,
  required final IconData icon,
  required final String title,
  required final String description,
  required final VoidCallback onTap,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: .start,
        children: [
          GradientIconTile(icon: icon),
          const SizedBox(height: AppSpacing.md),
          Text(title, style: context.text.bodyStrong),
          const SizedBox(height: AppSpacing.xs),
          Text(description, style: context.text.caption.copyWith(color: context.colors.textSecondary)),
        ],
      ),
    );
  }
}
