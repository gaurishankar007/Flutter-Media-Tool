import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_tool/core/messages/app_messages.dart';
import 'package:media_tool/domain/models/recent_preview.dart';
import 'package:media_tool/ui/core/themes/app_spacing.dart';
import 'package:media_tool/ui/core/ui/base/buttons/ghost_button.dart';
import 'package:media_tool/ui/core/ui/base/cards/app_card.dart';
import 'package:media_tool/ui/core/ui/base/text/section_header.dart';
import 'package:media_tool/ui/features/download/providers/recent_previews/recent_previews_notifier.dart';
import 'package:media_tool/ui/features/download/views/download/widgets/recent/recent_preview_row.dart';

/// Links whose preview loaded before, newest first (5, or all with Show all).
/// Hidden when there are none.
class const RecentPreviewsSection({super.key, required final ValueChanged<RecentPreview> onOpen})
    extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(recentPreviewsProvider);
    final notifier = ref.read(recentPreviewsProvider.notifier);
    if (state.previews.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: .stretch,
      children: [
        SectionHeader(
          title: DownloadMessages.recent,
          trailing: GhostButton(label: DownloadMessages.clearRecent, onPressed: notifier.clear),
        ),
        AppCard(
          padding: const .symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
          child: Column(
            crossAxisAlignment: .stretch,
            children: [
              for (final preview in state.visible)
                RecentPreviewRow(
                  key: ValueKey(preview.url),
                  preview: preview,
                  onOpen: () => onOpen(preview),
                  onRemove: () => notifier.remove(preview.url),
                ),
              if (state.canExpand)
                Align(
                  child: GhostButton(
                    label: state.showAll
                        ? DownloadMessages.showLessRecent
                        : DownloadMessages.showAllRecent(state.previews.length),
                    onPressed: notifier.toggleShowAll,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
