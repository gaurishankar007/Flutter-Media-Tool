import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_tool/ui/features/library/providers/library/library_notifier.dart';
import 'package:media_tool/ui/features/library/widgets/selection_actions_bar.dart';

/// The Library's multi-select bar. Select all covers every visible item, so
/// Save to folder can copy the whole Library at once.
class const SelectionBar({super.key}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(libraryProvider.select((state) => state.selected));
    final notifier = ref.read(libraryProvider.notifier);
    return SelectionActionsBar(
      selected: selected,
      onSelectAll: notifier.toggleSelectAll,
      onDeleted: notifier.stopSelecting,
    );
  }
}
