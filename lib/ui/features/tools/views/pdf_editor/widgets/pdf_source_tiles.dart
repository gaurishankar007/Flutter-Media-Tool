import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_tool/core/messages/app_messages.dart';
import 'package:media_tool/ui/core/themes/app_spacing.dart';
import 'package:media_tool/ui/core/ui/base/cards/source_tile.dart';
import 'package:media_tool/ui/core/ui/base/progress/gradient_progress_bar.dart';
import 'package:media_tool/ui/features/tools/providers/pdf_editor/pdf_editor_notifier.dart';
import 'package:media_tool/ui/features/tools/views/pdf_editor/widgets/pdf_pick.dart';

/// The empty editor: where to take the first pages from.
class const PdfSourceTiles({super.key}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(pdfEditorProvider.notifier);
    final reading = ref.watch(pdfEditorProvider.select((state) => state.isReading));
    return Column(
      crossAxisAlignment: .stretch,
      spacing: AppSpacing.md,
      children: [
        SourceTile(
          icon: Symbols.video_library_rounded,
          title: ToolsMessages.fromLibrary,
          subtitle: ToolsMessages.fromLibraryBody,
          onTap: reading ? null : () => pickLibraryPages(context, ref),
        ),
        SourceTile(
          icon: Symbols.photo_library_rounded,
          title: ToolsMessages.fromPhotos,
          subtitle: ToolsMessages.fromPhotosPagesBody,
          onTap: reading ? null : () => notifier.pick(.photos),
        ),
        SourceTile(
          icon: Symbols.folder_rounded,
          title: ToolsMessages.fromFiles,
          subtitle: ToolsMessages.filesPagesBody,
          onTap: reading ? null : () => notifier.pick(.files),
        ),
        if (reading) ...[const GradientProgressBar(), const Text(ToolsMessages.reading, textAlign: .center)],
      ],
    );
  }
}
