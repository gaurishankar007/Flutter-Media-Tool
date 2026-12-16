import 'package:material_ui/material_ui.dart';
import 'package:media_tool/core/messages/app_messages.dart';
import 'package:media_tool/domain/models/convert_format.dart';
import 'package:media_tool/domain/models/pdf_edit.dart';
import 'package:media_tool/domain/models/pdf_layout.dart';
import 'package:media_tool/ui/features/tools/views/tool/widgets/choice_section.dart';
import 'package:media_tool/ui/features/tools/views/tool/widgets/option_note.dart';

/// Pages as images: JPG or PNG, and how sharp.
class const PdfImagesSection({
  super.key,
  required final PdfExport export,
  required final int pageCount,
  required final void Function(PdfExport Function(PdfExport export) edit) onChanged,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: .stretch,
      children: [
        ChoiceSection<ConvertFormat>(
          title: ToolsMessages.imageFormat,
          choices: [
            for (final format in const [ConvertFormat.jpg, ConvertFormat.png]) (value: format, label: format.label),
          ],
          selected: export.imageFormat,
          onSelected: (format) => onChanged((export) => export.copyWith(imageFormat: format)),
        ),
        ChoiceSection<PdfRenderDpi>(
          title: ToolsMessages.quality,
          choices: [
            for (final (dpi, name) in const [
              (PdfRenderDpi.screen, ToolsMessages.dpiScreen),
              (PdfRenderDpi.standard, ToolsMessages.dpiStandard),
              (PdfRenderDpi.print, ToolsMessages.dpiPrint),
            ])
              (value: dpi, label: '$name · ${ToolsMessages.dpi(dpi.dpi)}'),
          ],
          selected: export.dpi,
          onSelected: (dpi) => onChanged((export) => export.copyWith(dpi: dpi)),
        ),
        OptionNote(text: ToolsMessages.makesImages(pageCount)),
      ],
    );
  }
}
