import 'package:auto_route/auto_route.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_tool/core/messages/app_messages.dart';
import 'package:media_tool/ui/core/utils/extensions/ref_extension.dart';
import 'package:media_tool/ui/features/tools/providers/pdf_editor/pdf_editor_notifier.dart';
import 'package:media_tool/ui/features/tools/views/pdf_editor/widgets/pdf_source_tiles.dart';
import 'package:media_tool/ui/features/tools/views/pdf_editor/widgets/pdf_workspace.dart';
import 'package:media_tool/ui/features/tools/widgets/editor_scaffold.dart';

/// Everything about PDFs on one screen: add PDFs and images → arrange their
/// pages → save as one PDF, several or images. See docs/features/tools.md.
@RoutePage()
class const PdfEditorScreen({super.key}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listenMessages(pdfEditorProvider, context);
    return EditorScaffold(
      tool: .editPdf,
      isEmpty: ref.watch(pdfEditorProvider.select((state) => state.isEmpty)),
      sourcesTitle: ToolsMessages.pickPages,
      sources: const PdfSourceTiles(),
      workspace: const PdfWorkspace(),
      onDone: ref.read(pdfEditorProvider.notifier).clear,
    );
  }
}
