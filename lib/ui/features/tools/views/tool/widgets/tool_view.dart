import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_tool/core/messages/app_messages.dart';
import 'package:media_tool/ui/core/themes/app_spacing.dart';
import 'package:media_tool/ui/core/ui/base/buttons/ghost_button.dart';
import 'package:media_tool/ui/core/ui/base/layout/screen_back_button.dart';
import 'package:media_tool/ui/core/ui/base/layout/screen_header.dart';
import 'package:media_tool/ui/core/ui/base/layout/screen_scroll_view.dart';
import 'package:media_tool/ui/core/ui/base/text/section_header.dart';
import 'package:media_tool/ui/core/utils/extensions/ref_extension.dart';
import 'package:media_tool/ui/features/system/widgets/system_usage_strip.dart';
import 'package:media_tool/ui/features/tools/models/tool.dart';
import 'package:media_tool/ui/features/tools/providers/tool_job/tool_job_notifier.dart';
import 'package:media_tool/ui/features/tools/providers/tool_sources/tool_sources_notifier.dart';
import 'package:media_tool/ui/features/tools/views/tool/widgets/tool_job_panel.dart';
import 'package:media_tool/ui/features/tools/views/tool/widgets/tool_options.dart';
import 'package:media_tool/ui/features/tools/views/tool/widgets/tool_result_actions.dart';
import 'package:media_tool/ui/features/tools/views/tool/widgets/tool_result_section.dart';
import 'package:media_tool/ui/features/tools/views/tool/widgets/tool_source_list.dart';
import 'package:media_tool/ui/features/tools/views/tool/widgets/tool_source_tiles.dart';
import 'package:media_tool/ui/features/tools/views/tool/widgets/tool_start_button.dart';

/// One tool's page: pick files → options → run → result. [modes] goes under
/// the header when a screen holds several tools.
class const ToolView({super.key, required final Tool tool, required final String title, final Widget? modes})
    extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasSources = ref.watch(toolSourcesProvider(tool).select((state) => state.sources.isNotEmpty));
    final job = ref.watch(toolJobProvider(tool).select((state) => (hasJob: state.hasJob, done: state.isDone)));
    final sourcesNotifier = ref.read(toolSourcesProvider(tool).notifier);

    ref
      ..listenMessages(toolSourcesProvider(tool), context)
      ..listenMessages(toolJobProvider(tool), context);

    void done() {
      ref.read(toolJobProvider(tool).notifier).reset();
      sourcesNotifier.clear();
    }

    return Scaffold(
      body: ScreenScrollView(
        bottomAction: switch ((job.hasJob, job.done)) {
          (true, true) => ToolResultActions(tool: tool, onDone: done),
          (false, _) when hasSources => ToolStartButton(tool: tool),
          _ => null,
        },
        children: [
          const ScreenBackButton(),
          ScreenHeader(title: title, subtitle: tool.body),
          const Padding(
            padding: .only(bottom: AppSpacing.lg),
            child: SystemUsageStrip(),
          ),
          ?modes,
          if (job.hasJob)
            if (job.done) ToolResultSection(tool: tool) else ToolJobPanel(tool: tool)
          else ...[
            SectionHeader(
              title: tool.multiple ? ToolsMessages.pickFiles : ToolsMessages.pickFile,
              trailing: hasSources && tool.multiple
                  ? GhostButton(label: ToolsMessages.clearAll, onPressed: sourcesNotifier.clear)
                  : null,
            ),
            if (hasSources) ToolSourceList(tool: tool) else ToolSourceTiles(tool: tool),
            if (hasSources) ToolOptions(tool: tool),
          ],
        ],
      ),
    );
  }
}
