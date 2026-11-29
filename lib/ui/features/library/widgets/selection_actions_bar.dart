import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_tool/core/messages/app_messages.dart';
import 'package:media_tool/ui/core/themes/app_spacing.dart';
import 'package:media_tool/ui/core/themes/theme.dart';
import 'package:media_tool/ui/core/ui/base/buttons/app_icon_button.dart';
import 'package:media_tool/ui/core/ui/base/buttons/ghost_button.dart';
import 'package:media_tool/ui/core/ui/base/cards/app_card.dart';
import 'package:media_tool/ui/features/library/models/library_entry.dart';
import 'package:media_tool/ui/features/library/providers/library_actions/library_actions_notifier.dart';
import 'package:media_tool/ui/features/library/widgets/item_action_sheet.dart';

/// Multi-select (Library and post page): count, Select all, an optional Done,
/// and Save to Photos / Save to folder / Share / Delete for [selected].
class const SelectionActionsBar({
  super.key,
  required final List<LibraryEntry> selected,
  required final VoidCallback onSelectAll,
  required final VoidCallback onDeleted,
  final VoidCallback? onDone,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final actions = ref.read(libraryActionsProvider.notifier);
    final ids = [for (final entry in selected) entry.id];
    final photoIds = [
      for (final entry in selected)
        if (entry.canSaveToPhotos) entry.id,
    ];
    final busy = ref.watch(libraryActionsProvider.select((state) => ids.any(state.busyIds.contains)));

    Future<void> delete() async {
      if (await confirmAndDelete(context, ref, ids)) {
        onDeleted();
      }
    }

    final count = Text(
      LibraryMessages.selected(ids.length),
      maxLines: 1,
      overflow: .ellipsis,
      style: context.text.bodyStrong,
    );
    final selectAll = GhostButton(label: CommonMessages.selectAll, onPressed: onSelectAll);
    final done = onDone == null ? null : GhostButton(label: LibraryMessages.done, onPressed: onDone);
    final buttons = [
      AppIconButton(
        icon: Symbols.photo_library_rounded,
        label: LibraryMessages.saveToPhotos,
        onPressed: photoIds.isEmpty || busy ? null : () => actions.saveToPhotos(photoIds),
      ),
      AppIconButton(
        icon: Symbols.drive_folder_upload_rounded,
        label: LibraryMessages.saveToFolder,
        onPressed: ids.isEmpty || busy ? null : () => actions.saveToFolder(ids),
      ),
      AppIconButton(
        icon: Symbols.ios_share_rounded,
        label: CommonMessages.share,
        onPressed: ids.isEmpty ? null : () => actions.share(ids),
      ),
      AppIconButton(
        icon: Symbols.delete_rounded,
        label: CommonMessages.delete,
        destructive: true,
        onPressed: ids.isEmpty || busy ? null : delete,
      ),
    ];

    return AppCard(
      padding: const .symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
      child: LayoutBuilder(
        // Narrow phones: count and Select all on top, the actions under them.
        builder: (context, constraints) => constraints.maxWidth < 420
            ? Column(
                crossAxisAlignment: .stretch,
                children: [
                  Row(
                    children: [
                      Expanded(child: count),
                      selectAll,
                      ?done,
                    ],
                  ),
                  Row(mainAxisAlignment: .end, spacing: AppSpacing.xs, children: buttons),
                ],
              )
            : Row(
                spacing: AppSpacing.xs,
                children: [
                  Expanded(child: count),
                  selectAll,
                  ?done,
                  ...buttons,
                ],
              ),
      ),
    );
  }
}
