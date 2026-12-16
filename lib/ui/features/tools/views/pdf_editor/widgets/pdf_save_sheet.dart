import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_tool/core/messages/app_messages.dart';
import 'package:media_tool/domain/models/pdf_edit.dart';
import 'package:media_tool/ui/core/ui/base/buttons/gradient_button.dart';
import 'package:media_tool/ui/core/ui/base/sheets/app_bottom_sheet.dart';
import 'package:media_tool/ui/features/tools/models/tool.dart';
import 'package:media_tool/ui/features/tools/providers/pdf_editor/pdf_editor_notifier.dart';
import 'package:media_tool/ui/features/tools/providers/tool_job/tool_job_notifier.dart';
import 'package:media_tool/ui/features/tools/views/pdf_editor/widgets/pdf_compression_section.dart';
import 'package:media_tool/ui/features/tools/views/pdf_editor/widgets/pdf_images_section.dart';
import 'package:media_tool/ui/features/tools/views/pdf_editor/widgets/pdf_paper_section.dart';
import 'package:media_tool/ui/features/tools/views/pdf_editor/widgets/pdf_parts_section.dart';
import 'package:media_tool/ui/features/tools/views/tool/widgets/choice_section.dart';

/// One PDF, several or images, the options that apply, and Save.
class const PdfSaveSheet({super.key}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(pdfEditorProvider);
    final change = ref.read(pdfEditorProvider.notifier).changeExport;
    final export = state.export;
    final request = state.request;

    return AppBottomSheet(
      title: ToolsMessages.saveFile,
      bottomAction: GradientButton(
        label: switch (export.output) {
          .single => ToolsMessages.savePdf,
          .parts => ToolsMessages.savePdfs,
          .images => ToolsMessages.saveImages,
        },
        icon: Symbols.check_rounded,
        expand: true,
        onPressed: request == null
            ? null
            : () {
                Navigator.of(context).pop();
                ref.read(toolJobProvider(Tool.editPdf).notifier).start(request);
              },
      ),
      child: Column(
        crossAxisAlignment: .stretch,
        children: [
          ChoiceSection<PdfOutput>(
            title: ToolsMessages.output,
            choices: const [
              (value: .single, label: ToolsMessages.onePdf),
              (value: .parts, label: ToolsMessages.severalPdfs),
              (value: .images, label: ToolsMessages.asImages),
            ],
            selected: export.output,
            onSelected: (output) => change((export) => export.copyWith(output: output)),
          ),
          if (export.output == .parts)
            PdfPartsSection(
              export: export,
              pageCount: state.pages.length,
              partCount: state.fileCount,
              onChanged: change,
            ),
          if (export.output == .images)
            PdfImagesSection(export: export, pageCount: state.pages.length, onChanged: change)
          else
            PdfCompressionSection(export: export, onChanged: change),
          if (state.hasPictures) PdfPaperSection(export: export, onChanged: change),
        ],
      ),
    );
  }
}
