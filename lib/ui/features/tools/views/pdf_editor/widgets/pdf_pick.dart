import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_tool/core/messages/app_messages.dart';
import 'package:media_tool/domain/models/tool_input.dart';
import 'package:media_tool/ui/core/ui/base/sheets/action_sheet.dart';
import 'package:media_tool/ui/core/ui/base/sheets/app_bottom_sheet.dart';
import 'package:media_tool/ui/features/library/widgets/library_picker_sheet.dart';
import 'package:media_tool/ui/features/tools/providers/pdf_editor/pdf_editor_notifier.dart';

/// Picks PDFs and images from the Library and adds their pages at the end.
Future<void> pickLibraryPages(BuildContext context, WidgetRef ref) async {
  final ids = await showAppBottomSheet<List<String>>(
    context,
    child: LibraryPickerSheet(
      kinds: const {.document, .photo},
      formats: ToolInput.pages.extensions,
      multiple: true,
      emptyText: ToolsMessages.libraryNothingFits,
    ),
  );
  if (ids != null && ids.isNotEmpty && context.mounted) {
    await ref.read(pdfEditorProvider.notifier).addFromLibrary(ids);
  }
}

/// Asks where to get more pages from.
Future<void> showAddPagesSheet(BuildContext context, WidgetRef ref) {
  final notifier = ref.read(pdfEditorProvider.notifier);
  return showActionSheet(
    context,
    title: ToolsMessages.addPages,
    actions: [
      (
        icon: Symbols.video_library_rounded,
        label: ToolsMessages.fromLibrary,
        onTap: () => pickLibraryPages(context, ref),
        destructive: false,
      ),
      (
        icon: Symbols.photo_library_rounded,
        label: ToolsMessages.fromPhotos,
        onTap: () => notifier.pick(.photos),
        destructive: false,
      ),
      (
        icon: Symbols.folder_rounded,
        label: ToolsMessages.fromFiles,
        onTap: () => notifier.pick(.files),
        destructive: false,
      ),
    ],
  );
}
