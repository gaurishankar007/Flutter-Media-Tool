import 'package:auto_route/auto_route.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_tool/core/messages/app_messages.dart';
import 'package:media_tool/ui/core/ui/base/layout/screen_back_button.dart';
import 'package:media_tool/ui/core/ui/base/layout/screen_scroll_view.dart';
import 'package:media_tool/ui/core/ui/base/text/section_header.dart';
import 'package:media_tool/ui/features/library/providers/library/library_notifier.dart';
import 'package:media_tool/ui/features/library/views/library_post/widgets/post_actions.dart';
import 'package:media_tool/ui/features/library/views/library_post/widgets/post_header.dart';
import 'package:media_tool/ui/features/library/views/library_post/widgets/post_item_grid.dart';
import 'package:media_tool/ui/features/library/widgets/library_actions_listener.dart';
import 'package:media_tool/ui/features/library/widgets/selection_actions_bar.dart';

/// One grouped post (a carousel download, or a tool's several outputs): its
/// details, actions for every item (or the selected ones), and a grid of the
/// items. Closes once they're all deleted. See docs/features/library.md#post-page.
@RoutePage()
class const LibraryPostScreen({super.key, required final String groupId}) extends HookConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final members = ref.watch(libraryProvider.select((state) => state.group(groupId)));
    // Selection on this page only; null when not selecting.
    final selection = useState<Set<String>?>(null);
    final selectedIds = selection.value?.intersection({for (final entry in members) entry.id});

    ref.listen(libraryProvider.select((state) => state.group(groupId).isEmpty), (_, empty) {
      if (empty && context.mounted) {
        context.router.maybePop();
      }
    });

    void toggle(String id) {
      final ids = {...?selectedIds};
      ids.contains(id) ? ids.remove(id) : ids.add(id);
      selection.value = ids;
    }

    void selectAll() {
      final all = {for (final entry in members) entry.id};
      selection.value = selectedIds != null && selectedIds.containsAll(all) ? {} : all;
    }

    return LibraryActionsListener(
      child: Scaffold(
        body: ScreenScrollView(
          children: [
            const ScreenBackButton(),
            if (members.isNotEmpty) ...[
              PostHeader(members: members),
              if (selectedIds == null)
                PostActions(members: members, onSelect: () => selection.value = {})
              else
                SelectionActionsBar(
                  selected: [
                    for (final entry in members)
                      if (selectedIds.contains(entry.id)) entry,
                  ],
                  onSelectAll: selectAll,
                  onDeleted: () => selection.value = null,
                  onDone: () => selection.value = null,
                ),
              const SectionHeader(title: LibraryMessages.postItems),
              PostItemGrid(members: members, selectedIds: selectedIds, onToggle: toggle),
            ],
          ],
        ),
      ),
    );
  }
}
