import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_tool/core/messages/app_messages.dart';
import 'package:media_tool/core/utils/format_utils.dart';
import 'package:media_tool/ui/core/ui/base/buttons/gradient_button.dart';
import 'package:media_tool/ui/core/ui/base/form/app_switch_tile.dart';
import 'package:media_tool/ui/core/ui/base/sheets/app_bottom_sheet.dart';
import 'package:media_tool/ui/features/tools/models/tool.dart';
import 'package:media_tool/ui/features/tools/providers/tool_job/tool_job_notifier.dart';
import 'package:media_tool/ui/features/tools/providers/video_editor/video_editor_notifier.dart';
import 'package:media_tool/ui/features/tools/views/tool/widgets/choice_section.dart';
import 'package:media_tool/ui/features/tools/views/tool/widgets/option_note.dart';

/// What saving will make, the choices that apply to this edit, and Save.
class const EditorSaveSheet({super.key}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(videoEditorProvider);
    final notifier = ref.read(videoEditorProvider.notifier);
    final edit = state.edit;
    final request = state.request;

    return AppBottomSheet(
      title: ToolsMessages.saveVideo,
      bottomAction: GradientButton(
        label: ToolsMessages.saveVideo,
        icon: Symbols.check_rounded,
        expand: true,
        onPressed: request == null
            ? null
            : () {
                Navigator.of(context).pop();
                ref.read(toolJobProvider(Tool.editVideo).notifier).start(request);
              },
      ),
      child: Column(
        crossAxisAlignment: .stretch,
        children: request == null
            ? const [OptionNote(text: ToolsMessages.nothingEdited, warning: true)]
            : [
                if (!request.separate)
                  OptionNote(text: ToolsMessages.resultLength(FormatUtils.clipTime(edit.videoSeconds))),
                if (request.canSeparate)
                  ChoiceSection<bool>(
                    title: ToolsMessages.output,
                    choices: const [
                      (value: false, label: ToolsMessages.oneVideo),
                      (value: true, label: ToolsMessages.separateVideos),
                    ],
                    selected: edit.separate,
                    onSelected: (separate) => notifier.setSeparate(separate: separate),
                  ),
                if (!request.separate && request.mixesSources && edit.shape == .original)
                  const OptionNote(text: ToolsMessages.fitNote),
                if (request.sounds.any((sound) => sound.endsAt > edit.videoSeconds + 0.1))
                  const OptionNote(text: ToolsMessages.soundCutNote),
                if (request.canCopy && request.cuts)
                  AppSwitchTile(
                    title: ToolsMessages.exactCut,
                    subtitle: ToolsMessages.exactCutBody,
                    icon: Symbols.content_cut_rounded,
                    value: edit.exact,
                    onChanged: (exact) => notifier.setExact(exact: exact),
                  )
                else if (!request.copies && !request.copiesPicture)
                  const OptionNote(text: ToolsMessages.reencodeNote),
              ],
      ),
    );
  }
}
