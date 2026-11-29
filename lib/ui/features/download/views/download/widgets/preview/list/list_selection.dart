import 'package:material_ui/material_ui.dart';
import 'package:media_tool/core/messages/app_messages.dart';
import 'package:media_tool/core/utils/format_utils.dart';
import 'package:media_tool/domain/models/list_category.dart';
import 'package:media_tool/domain/models/list_entry.dart';
import 'package:media_tool/ui/core/themes/app_spacing.dart';
import 'package:media_tool/ui/core/themes/theme.dart';
import 'package:media_tool/ui/core/ui/base/buttons/ghost_button.dart';
import 'package:media_tool/ui/features/download/views/download/widgets/preview/list/list_group_tile.dart';

/// A playlist / channel's videos in groups: regular videos by length, then
/// Shorts and past live streams. "N of M selected · total length · estimated size" and
/// Select all / none above. See docs/features/download.md#playlists-and-channels.
class const ListSelection({
  super.key,
  required final List<ListEntry> entries,
  required final List<({ListCategory category, List<int> indexes})> groups,
  required final Set<int> selected,
  required final int selectedSeconds,
  required final int estimatedBytes,
  required final bool sizeIsPartial,
  required final ValueChanged<ListCategory> onToggleGroup,
  required final ValueChanged<int> onToggleEntry,
  required final VoidCallback onToggleAll,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final allSelected = selected.length == entries.length;
    final videoGroups = groups.where((group) => group.category.isVideo).toList();
    final otherGroups = groups.where((group) => !group.category.isVideo).toList();

    Widget tile(({ListCategory category, List<int> indexes}) group) => ListGroupTile(
      category: group.category,
      entries: entries,
      indexes: group.indexes,
      selected: selected,
      onToggleGroup: () => onToggleGroup(group.category),
      onToggleEntry: onToggleEntry,
    );

    return Column(
      crossAxisAlignment: .stretch,
      spacing: AppSpacing.xs,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                [
                  DownloadMessages.listSelected(selected.length, entries.length),
                  if (selectedSeconds > 0) DownloadMessages.totalLength(selectedSeconds),
                  if (estimatedBytes > 0)
                    DownloadMessages.estimatedSize(FormatUtils.bytes(estimatedBytes), partial: sizeIsPartial),
                ].join(' · '),
                style: context.text.label.copyWith(color: colors.textSecondary),
              ),
            ),
            GhostButton(
              label: allSelected ? CommonMessages.selectNone : CommonMessages.selectAll,
              onPressed: onToggleAll,
            ),
          ],
        ),
        // "Videos" only needs a heading when Shorts or live streams follow.
        if (videoGroups.isNotEmpty && otherGroups.isNotEmpty)
          Padding(
            padding: const .only(top: AppSpacing.sm),
            child: Text(DownloadMessages.listVideos, style: context.text.label.copyWith(color: colors.textMuted)),
          ),
        ...videoGroups.map(tile),
        if (otherGroups.isNotEmpty && videoGroups.isNotEmpty) const Divider(height: AppSpacing.lg),
        ...otherGroups.map(tile),
      ],
    );
  }
}
