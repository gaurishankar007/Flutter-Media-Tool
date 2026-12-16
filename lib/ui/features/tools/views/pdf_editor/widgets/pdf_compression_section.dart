import 'package:material_ui/material_ui.dart';
import 'package:media_tool/core/messages/app_messages.dart';
import 'package:media_tool/domain/models/pdf_edit.dart';
import 'package:media_tool/domain/models/pdf_layout.dart';
import 'package:media_tool/ui/features/tools/views/tool/widgets/choice_section.dart';
import 'package:media_tool/ui/features/tools/views/tool/widgets/option_note.dart';

/// How much smaller to make the PDF, and what that does to text.
class const PdfCompressionSection({
  super.key,
  required final PdfExport export,
  required final void Function(PdfExport Function(PdfExport export) edit) onChanged,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: .stretch,
      children: [
        ChoiceSection<PdfCompressLevel?>(
          title: ToolsMessages.compression,
          choices: const [
            (value: null, label: ToolsMessages.compressNone),
            (value: .light, label: ToolsMessages.compressLight),
            (value: .medium, label: ToolsMessages.compressMedium),
            (value: .strong, label: ToolsMessages.compressStrong),
          ],
          selected: export.compression,
          onSelected: (level) => onChanged((export) => export.copyWith(compression: () => level)),
        ),
        if (export.compression != null) const OptionNote(text: ToolsMessages.compressNote),
      ],
    );
  }
}
