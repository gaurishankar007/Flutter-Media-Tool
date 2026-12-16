import 'package:auto_route/auto_route.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_tool/core/messages/app_messages.dart';
import 'package:media_tool/ui/core/ui/base/layout/screen_header.dart';
import 'package:media_tool/ui/core/ui/base/layout/screen_scroll_view.dart';
import 'package:media_tool/ui/features/tools/views/tools/widgets/tools_grid.dart';

/// The Tools tab: every tool in one grid. Each opens its own screen.
/// See docs/features/tools.md.
@RoutePage()
class const ToolsScreen({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const ScreenScrollView(
      children: [
        ScreenHeader(title: ToolsMessages.title, subtitle: ToolsMessages.subtitle),
        ToolsGrid(),
      ],
    );
  }
}
