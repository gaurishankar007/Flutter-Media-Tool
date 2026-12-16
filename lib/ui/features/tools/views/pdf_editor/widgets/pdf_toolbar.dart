import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_tool/core/messages/app_messages.dart';
import 'package:media_tool/ui/core/themes/app_spacing.dart';
import 'package:media_tool/ui/features/tools/providers/pdf_editor/pdf_editor_notifier.dart';
import 'package:media_tool/ui/features/tools/views/pdf_editor/widgets/pdf_pick.dart';
import 'package:media_tool/ui/features/tools/widgets/editor_tool_button.dart';

/// Every page tool: one scrolling row, or several rows when it [wraps] (the
/// side panel). Most act on the selected pages.
class const PdfToolbar({super.key, final bool wraps = false}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (reading, hasPages, hasSelection, allSelected) = ref.watch(
      pdfEditorProvider.select(
        (state) => (
          state.isReading,
          state.pages.isNotEmpty,
          state.selected.isNotEmpty,
          state.selected.isNotEmpty && state.selected.length == state.pages.length,
        ),
      ),
    );
    final notifier = ref.read(pdfEditorProvider.notifier);
    final canMove = hasSelection && !allSelected;
    final tools = [
      EditorToolButton(
        icon: Symbols.note_add_rounded,
        label: ToolsMessages.addPages,
        onPressed: reading ? null : () => showAddPagesSheet(context, ref),
      ),
      EditorToolButton(
        icon: allSelected ? Symbols.deselect_rounded : Symbols.select_all_rounded,
        label: allSelected ? ToolsMessages.selectNone : ToolsMessages.selectAll,
        onPressed: hasPages ? notifier.toggleAll : null,
      ),
      EditorToolButton(
        icon: Symbols.rotate_left_rounded,
        label: ToolsMessages.rotateLeft,
        onPressed: hasSelection ? () => notifier.rotateSelected(-1) : null,
      ),
      EditorToolButton(
        icon: Symbols.rotate_right_rounded,
        label: ToolsMessages.rotateRight,
        onPressed: hasSelection ? () => notifier.rotateSelected(1) : null,
      ),
      EditorToolButton(
        icon: Symbols.arrow_back_rounded,
        label: ToolsMessages.moveLeft,
        onPressed: canMove ? () => notifier.moveSelected(-1) : null,
      ),
      EditorToolButton(
        icon: Symbols.arrow_forward_rounded,
        label: ToolsMessages.moveRight,
        onPressed: canMove ? () => notifier.moveSelected(1) : null,
      ),
      EditorToolButton(
        icon: Symbols.delete_rounded,
        label: CommonMessages.delete,
        destructive: true,
        onPressed: hasSelection ? notifier.deleteSelected : null,
      ),
    ];
    if (wraps) {
      return Wrap(runSpacing: AppSpacing.xs, children: tools);
    }
    return Center(
      child: SingleChildScrollView(
        scrollDirection: .horizontal,
        padding: const .symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
        child: Row(children: tools),
      ),
    );
  }
}
