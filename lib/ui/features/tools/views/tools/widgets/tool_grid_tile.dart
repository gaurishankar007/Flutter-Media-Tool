import 'package:material_ui/material_ui.dart';
import 'package:media_tool/ui/core/themes/app_spacing.dart';
import 'package:media_tool/ui/core/themes/theme.dart';
import 'package:media_tool/ui/core/ui/base/cards/app_card.dart';
import 'package:media_tool/ui/core/ui/base/icons/gradient_icon_tile.dart';

/// One tool in the hub grid: its icon and name. The description shows on
/// hover / long press; the tool's own screen repeats it.
class const ToolGridTile({
  super.key,
  required final IconData icon,
  required final String title,
  required final String description,
  required final VoidCallback onTap,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final style = context.text.label.copyWith(color: context.colors.textPrimary);
    // Room for two lines on every tile, so a row's tiles line up.
    final lineHeight = MediaQuery.textScalerOf(context).scale(style.fontSize!) * style.height!;
    return Tooltip(
      message: description,
      child: AppCard(
        onTap: onTap,
        padding: const .symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.md),
        child: Column(
          spacing: AppSpacing.sm,
          children: [
            GradientIconTile(icon: icon),
            SizedBox(
              height: lineHeight * 2,
              child: Text(
                title,
                style: style,
                textAlign: .center,
                maxLines: 2,
                overflow: .ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
