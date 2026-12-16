import 'package:material_ui/material_ui.dart';
import 'package:media_tool/core/messages/app_messages.dart';
import 'package:media_tool/domain/models/pdf_edit.dart';
import 'package:media_tool/domain/models/pdf_layout.dart';
import 'package:media_tool/ui/features/tools/views/tool/widgets/choice_section.dart';
import 'package:media_tool/ui/features/tools/views/tool/widgets/option_note.dart';

/// The pages pictures are put on: size, orientation and margin.
class const PdfPaperSection({
  super.key,
  required final PdfExport export,
  required final void Function(PdfExport Function(PdfExport export) edit) onChanged,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: .stretch,
      children: [
        ChoiceSection<PdfPaperSize>(
          title: ToolsMessages.imagePages,
          choices: const [
            (value: .a4, label: ToolsMessages.pageA4),
            (value: .letter, label: ToolsMessages.pageLetter),
            (value: .fit, label: ToolsMessages.pageFit),
          ],
          selected: export.paper,
          onSelected: (paper) => onChanged((export) => export.copyWith(paper: paper)),
        ),
        // A fitted page takes the picture's own shape.
        if (export.paper == .fit)
          const OptionNote(text: ToolsMessages.orientationFitNote)
        else
          ChoiceSection<PdfOrientation>(
            title: ToolsMessages.orientation,
            choices: const [
              (value: .auto, label: ToolsMessages.orientationAuto),
              (value: .portrait, label: ToolsMessages.orientationPortrait),
              (value: .landscape, label: ToolsMessages.orientationLandscape),
            ],
            selected: export.orientation,
            onSelected: (orientation) => onChanged((export) => export.copyWith(orientation: orientation)),
          ),
        ChoiceSection<PdfMargin>(
          title: ToolsMessages.margin,
          choices: const [
            (value: .none, label: ToolsMessages.marginNone),
            (value: .small, label: ToolsMessages.marginSmall),
            (value: .large, label: ToolsMessages.marginLarge),
          ],
          selected: export.margin,
          onSelected: (margin) => onChanged((export) => export.copyWith(margin: margin)),
        ),
      ],
    );
  }
}
