import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_tool/core/messages/app_messages.dart';
import 'package:media_tool/ui/core/providers/screen_type/screen_type.dart';
import 'package:media_tool/ui/core/themes/app_spacing.dart';
import 'package:media_tool/ui/core/themes/theme.dart';
import 'package:media_tool/ui/core/ui/base/progress/gradient_progress_bar.dart';
import 'package:media_tool/ui/core/ui/base/sheets/app_bottom_sheet.dart';
import 'package:media_tool/ui/features/tools/providers/pdf_editor/pdf_editor_notifier.dart';
import 'package:media_tool/ui/features/tools/views/pdf_editor/widgets/pdf_page_grid.dart';
import 'package:media_tool/ui/features/tools/views/pdf_editor/widgets/pdf_save_sheet.dart';
import 'package:media_tool/ui/features/tools/views/pdf_editor/widgets/pdf_toolbar.dart';
import 'package:media_tool/ui/features/tools/widgets/editor_top_bar.dart';

/// The PDF editor itself: every page in a grid, and the tools for the selected
/// ones: in a strip at the bottom, or a side panel on wide windows.
class const PdfWorkspace({super.key}) extends ConsumerWidget {
  static const _panelWidth = 296.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (canUndo, canRedo, hasPages, reading, typing, pageCount, selectedCount) = ref.watch(
      pdfEditorProvider.select(
        (state) => (
          state.undo.isNotEmpty,
          state.redo.isNotEmpty,
          state.pages.isNotEmpty,
          state.isReading,
          state.locked.isNotEmpty,
          state.pages.length,
          state.selected.length,
        ),
      ),
    );
    final notifier = ref.read(pdfEditorProvider.notifier);
    final summary = Text(
      selectedCount == 0 ? ToolsMessages.pageCount(pageCount) : ToolsMessages.pagesSelected(selectedCount),
      textAlign: .center,
      style: context.text.label.copyWith(color: context.colors.textSecondary),
    );

    return CallbackShortcuts(
      // Off while a password may be typed: Backspace and the arrows belong to the field then.
      bindings: typing
          ? const {}
          : {
              const SingleActivator(LogicalKeyboardKey.delete): notifier.deleteSelected,
              const SingleActivator(LogicalKeyboardKey.backspace): notifier.deleteSelected,
              const SingleActivator(LogicalKeyboardKey.arrowLeft): () => notifier.moveSelected(-1),
              const SingleActivator(LogicalKeyboardKey.arrowRight): () => notifier.moveSelected(1),
              for (final (meta, control) in [(true, false), (false, true)]) ...{
                SingleActivator(LogicalKeyboardKey.keyA, meta: meta, control: control): notifier.toggleAll,
                SingleActivator(LogicalKeyboardKey.keyZ, meta: meta, control: control): notifier.undo,
                SingleActivator(LogicalKeyboardKey.keyZ, meta: meta, control: control, shift: true): notifier.redo,
              },
            },
      child: Focus(
        autofocus: true,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = ScreenType.fromWidth(constraints.maxWidth) == .desktop;
            return Column(
              crossAxisAlignment: .stretch,
              children: [
                EditorTopBar(
                  onUndo: canUndo ? notifier.undo : null,
                  onRedo: canRedo ? notifier.redo : null,
                  onDiscard: notifier.clear,
                  onSave: hasPages
                      ? () => showAppBottomSheet<void>(context, ownLayout: true, child: const PdfSaveSheet())
                      : null,
                ),
                if (reading) const GradientProgressBar(),
                if (wide)
                  Expanded(
                    child: Row(
                      crossAxisAlignment: .stretch,
                      children: [
                        const Expanded(child: PdfPageGrid()),
                        VerticalDivider(width: 1, color: context.colors.outline),
                        SizedBox(
                          width: _panelWidth,
                          child: SingleChildScrollView(
                            padding: const .all(AppSpacing.lg),
                            child: Column(
                              crossAxisAlignment: .stretch,
                              spacing: AppSpacing.lg,
                              children: [summary, const PdfToolbar(wraps: true)],
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                else ...[
                  const Expanded(child: PdfPageGrid()),
                  const SizedBox(height: AppSpacing.sm),
                  summary,
                  const PdfToolbar(),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}
