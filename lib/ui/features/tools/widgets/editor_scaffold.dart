import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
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
import 'package:media_tool/ui/features/tools/views/tool/widgets/tool_job_panel.dart';
import 'package:media_tool/ui/features/tools/views/tool/widgets/tool_result_actions.dart';
import 'package:media_tool/ui/features/tools/views/tool/widgets/tool_result_section.dart';

/// The stages the video and PDF editors share: [sources] under [sourcesTitle]
/// while there's nothing to edit, the [workspace], then [tool]'s running job
/// and its result. [onDone] clears the edit.
class const EditorScaffold({
  super.key,
  required final Tool tool,
  required final bool isEmpty,
  required final String sourcesTitle,
  required final Widget sources,
  required final Widget workspace,
  required final VoidCallback onDone,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final job = ref.watch(toolJobProvider(tool).select((state) => (hasJob: state.hasJob, done: state.isDone)));
    final jobNotifier = ref.read(toolJobProvider(tool).notifier);
    ref.listenMessages(toolJobProvider(tool), context);

    if (!job.hasJob && !isEmpty) {
      return Scaffold(body: SafeArea(child: workspace));
    }
    return Scaffold(
      body: ScreenScrollView(
        bottomAction: job.done
            ? ToolResultActions(
                tool: tool,
                onDone: () {
                  jobNotifier.reset();
                  onDone();
                },
              )
            : null,
        children: [
          const ScreenBackButton(),
          ScreenHeader(title: tool.title, subtitle: tool.body),
          const Padding(
            padding: .only(bottom: AppSpacing.lg),
            child: SystemUsageStrip(),
          ),
          if (!job.hasJob) ...[
            SectionHeader(title: sourcesTitle),
            sources,
          ] else if (!job.done)
            ToolJobPanel(tool: tool)
          else ...[
            ToolResultSection(tool: tool),
            Center(
              child: GhostButton(
                label: ToolsMessages.keepEditing,
                icon: Symbols.edit_rounded,
                onPressed: jobNotifier.reset,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
