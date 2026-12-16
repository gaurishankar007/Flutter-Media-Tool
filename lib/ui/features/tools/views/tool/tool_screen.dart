import 'package:auto_route/auto_route.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_tool/ui/features/tools/models/tool.dart';
import 'package:media_tool/ui/features/tools/views/tool/widgets/tool_view.dart';

/// A single tool (the image editor). See docs/features/tools.md#tool-screen.
@RoutePage()
class const ToolScreen({super.key, required final Tool tool}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => ToolView(tool: tool, title: tool.title);
}
