import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_tool/core/messages/app_messages.dart';
import 'package:media_tool/domain/models/pdf_edit.dart';
import 'package:media_tool/ui/core/themes/app_spacing.dart';
import 'package:media_tool/ui/core/ui/base/form/app_slider.dart';
import 'package:media_tool/ui/core/ui/base/form/app_text_field.dart';
import 'package:media_tool/ui/features/tools/views/tool/widgets/choice_section.dart';
import 'package:media_tool/ui/features/tools/views/tool/widgets/option_note.dart';

/// Several PDFs: every page, every few pages, or typed ranges; and how many
/// that makes ([partCount] is null when the ranges can't be read).
class const PdfPartsSection({
  super.key,
  required final PdfExport export,
  required final int pageCount,
  required final int? partCount,
  required final void Function(PdfExport Function(PdfExport export) edit) onChanged,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final single = pageCount < 2;
    return Column(
      crossAxisAlignment: .stretch,
      children: [
        ChoiceSection<PdfSplitMode>(
          title: ToolsMessages.splitHow,
          choices: const [
            (value: .each, label: ToolsMessages.splitEach),
            (value: .every, label: ToolsMessages.splitEvery),
            (value: .ranges, label: ToolsMessages.splitRanges),
          ],
          selected: export.splitMode,
          onSelected: (mode) => onChanged((export) => export.copyWith(splitMode: mode)),
        ),
        const SizedBox(height: AppSpacing.lg),
        switch (export.splitMode) {
          .each => const SizedBox.shrink(),
          .every => AppSlider(
            label: ToolsMessages.pagesPerPart,
            valueLabel: '${export.pagesPerPart}',
            value: export.pagesPerPart.clamp(1, single ? 2 : pageCount).toDouble(),
            min: 1,
            max: single ? 2 : pageCount.toDouble(),
            divisions: single ? 1 : pageCount - 1,
            onChanged: single ? null : (value) => onChanged((export) => export.copyWith(pagesPerPart: value.round())),
          ),
          .ranges => AppTextField(
            initialValue: export.ranges,
            hint: ToolsMessages.rangesHint,
            icon: Symbols.format_list_numbered_rounded,
            keyboardType: .visiblePassword,
            onChanged: (ranges) => onChanged((export) => export.copyWith(ranges: ranges)),
          ),
        },
        switch (partCount) {
          null => const OptionNote(text: ToolsMessages.rangesInvalid, warning: true),
          0 => const SizedBox.shrink(),
          final count => OptionNote(text: ToolsMessages.splitParts(count)),
        },
      ],
    );
  }
}
