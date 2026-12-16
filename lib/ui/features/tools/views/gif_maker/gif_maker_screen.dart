import 'package:auto_route/auto_route.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_tool/core/messages/app_messages.dart';
import 'package:media_tool/ui/core/ui/base/form/segmented_picker.dart';
import 'package:media_tool/ui/features/tools/models/tool.dart';
import 'package:media_tool/ui/features/tools/providers/tool_job/tool_job_notifier.dart';
import 'package:media_tool/ui/features/tools/providers/tool_sources/tool_sources_notifier.dart';
import 'package:media_tool/ui/features/tools/views/tool/widgets/tool_view.dart';

/// Video to GIF, images to GIF and GIF to MP4 on one screen. Each mode keeps
/// its own files, options and job, so switching loses nothing.
/// See docs/features/tools.md.
@RoutePage()
class const GifMakerScreen({super.key}) extends HookConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Comes back to the mode with a job, else the one with picked files.
    final mode = useState(
      useMemoized(
        () =>
            Tool.gifTools.where((tool) => ref.read(toolJobProvider(tool)).hasJob).firstOrNull ??
            Tool.gifTools.where((tool) => ref.read(toolSourcesProvider(tool)).sources.isNotEmpty).firstOrNull ??
            .videoToGif,
      ),
    );
    return ToolView(
      key: ValueKey(mode.value),
      tool: mode.value,
      title: ToolsMessages.gifMaker,
      modes: SegmentedPicker<Tool>(
        segments: const [
          (value: .videoToGif, label: ToolsMessages.gifFromVideo, icon: null),
          (value: .imagesToGif, label: ToolsMessages.gifFromImages, icon: null),
          (value: .gifToVideo, label: ToolsMessages.gifToMp4, icon: null),
        ],
        selected: mode.value,
        onSelected: (tool) => mode.value = tool,
      ),
    );
  }
}
