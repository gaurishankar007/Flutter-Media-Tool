import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_tool/core/messages/app_messages.dart';
import 'package:media_tool/domain/models/video_shape.dart';
import 'package:media_tool/ui/core/themes/app_spacing.dart';
import 'package:media_tool/ui/features/tools/providers/video_editor/video_editor_notifier.dart';
import 'package:media_tool/ui/features/tools/views/tool/widgets/choice_section.dart';
import 'package:media_tool/ui/features/tools/views/tool/widgets/option_note.dart';

/// The saved video's shape, and whether the picture fills it or fits inside.
class const EditorFrameSheet({super.key}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (shape, fills) = ref.watch(videoEditorProvider.select((state) => (state.edit.shape, state.edit.fills)));
    final notifier = ref.read(videoEditorProvider.notifier);
    return Column(
      mainAxisSize: .min,
      crossAxisAlignment: .stretch,
      children: [
        ChoiceSection<VideoShape>(
          title: ToolsMessages.shape,
          choices: const [
            (value: .original, label: ToolsMessages.shapeOriginal),
            (value: .wide, label: ToolsMessages.shapeWide),
            (value: .vertical, label: ToolsMessages.shapeVertical),
            (value: .portrait, label: ToolsMessages.shapePortrait),
            (value: .square, label: ToolsMessages.shapeSquare),
            (value: .cinema, label: ToolsMessages.shapeCinema),
          ],
          selected: shape,
          onSelected: notifier.setShape,
        ),
        if (shape != .original) ...[
          ChoiceSection<bool>(
            title: ToolsMessages.pictureFit,
            choices: const [
              (value: true, label: ToolsMessages.fillFrame),
              (value: false, label: ToolsMessages.fitFrame),
            ],
            selected: fills,
            onSelected: (fills) => notifier.setFills(fills: fills),
          ),
          OptionNote(text: fills ? ToolsMessages.fillFrameNote : ToolsMessages.fitFrameNote),
        ],
        const OptionNote(text: ToolsMessages.zoomNote),
        const SizedBox(height: AppSpacing.lg),
      ],
    );
  }
}
