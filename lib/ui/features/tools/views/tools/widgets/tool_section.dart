import 'package:auto_route/auto_route.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_tool/routing/routes.gr.dart';
import 'package:media_tool/ui/core/themes/app_spacing.dart';
import 'package:media_tool/ui/core/ui/base/text/section_header.dart';
import 'package:media_tool/ui/features/tools/models/tool.dart';
import 'package:media_tool/ui/features/tools/models/tool_category.dart';
import 'package:media_tool/ui/features/tools/views/tools/widgets/tool_grid_tile.dart';

/// One hub section: its title and its tools as a grid, three across on
/// phones and up to six on wide screens.
class const ToolSection({super.key, required final ToolCategory category}) extends StatelessWidget {
  static const _minTileWidth = 104.0;

  @override
  Widget build(BuildContext context) {
    final tools = [
      for (final tool in Tool.values)
        if (tool.category == category) tool,
    ];
    return Column(
      crossAxisAlignment: .stretch,
      children: [
        SectionHeader(title: category.label),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = (constraints.maxWidth / _minTileWidth).floor().clamp(3, 6);
            final width = (constraints.maxWidth - AppSpacing.sm * (columns - 1)) / columns;
            return Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final tool in tools)
                  SizedBox(
                    width: width,
                    child: ToolGridTile(
                      icon: tool.icon,
                      title: tool.title,
                      description: tool.body,
                      onTap: () => context.router.push(ToolRoute(tool: tool)),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}
