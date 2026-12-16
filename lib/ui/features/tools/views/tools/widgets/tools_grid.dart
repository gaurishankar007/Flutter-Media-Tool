import 'package:auto_route/auto_route.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_tool/ui/core/themes/app_spacing.dart';
import 'package:media_tool/ui/features/tools/models/tool_card.dart';
import 'package:media_tool/ui/features/tools/views/tools/widgets/tool_grid_tile.dart';

/// Every tool as a card: two across on phones, three on wider screens. Cards
/// in a row share its tallest one's height.
class const ToolsGrid({super.key}) extends StatelessWidget {
  static const _minTileWidth = 200.0;

  @override
  Widget build(BuildContext context) {
    const cards = ToolCard.values;
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = (constraints.maxWidth / _minTileWidth).floor().clamp(2, 3);
        return Column(
          spacing: AppSpacing.md,
          children: [
            for (var first = 0; first < cards.length; first += columns)
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: .stretch,
                  spacing: AppSpacing.md,
                  children: [
                    for (var index = first; index < first + columns; index++)
                      Expanded(
                        child: switch (cards.elementAtOrNull(index)) {
                          final card? => ToolGridTile(
                            icon: card.icon,
                            title: card.title,
                            description: card.body,
                            onTap: () => context.router.push(card.route),
                          ),
                          // Keeps a short last row's cards as wide as the others.
                          null => const SizedBox.shrink(),
                        },
                      ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}
