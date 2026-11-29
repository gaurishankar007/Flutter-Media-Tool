import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_tool/core/messages/app_messages.dart';
import 'package:media_tool/domain/models/list_category.dart';
import 'package:media_tool/domain/models/list_entry.dart';
import 'package:media_tool/ui/core/themes/app_motion.dart';
import 'package:media_tool/ui/core/themes/app_spacing.dart';
import 'package:media_tool/ui/core/themes/theme.dart';
import 'package:media_tool/ui/core/ui/base/buttons/app_icon_button.dart';
import 'package:media_tool/ui/core/ui/base/buttons/ghost_button.dart';
import 'package:media_tool/ui/features/download/views/download/widgets/preview/list/list_checkbox.dart';
import 'package:media_tool/ui/features/download/views/download/widgets/preview/list/list_entry_row.dart';

/// One playlist / channel group ("5–30 min", "Shorts"): a checkbox that
/// chooses the whole group, its count and total length, and its videos when
/// expanded, a page at a time (channels can have thousands).
class const ListGroupTile({
  super.key,
  required final ListCategory category,

  /// Every video of the list; [indexes] are this group's.
  required final List<ListEntry> entries,
  required final List<int> indexes,
  required final Set<int> selected,
  required final VoidCallback onToggleGroup,
  required final ValueChanged<int> onToggleEntry,
}) extends HookWidget {
  static const _pageSize = 30;

  @override
  Widget build(BuildContext context) {
    final expanded = useState(false);
    final shown = useState(_pageSize);
    final colors = context.colors;

    final chosen = indexes.where(selected.contains).length;
    final seconds = indexes.fold(0, (sum, index) => sum + (entries[index].durationSeconds ?? 0));
    final visible = indexes.take(shown.value).toList();
    final remaining = indexes.length - visible.length;

    return Column(
      crossAxisAlignment: .stretch,
      children: [
        MergeSemantics(
          child: InkWell(
            onTap: onToggleGroup,
            borderRadius: AppRadius.mdAll,
            child: Row(
              spacing: AppSpacing.sm,
              children: [
                ListCheckbox(
                  value: switch (chosen) {
                    0 => false,
                    _ when chosen == indexes.length => true,
                    _ => null,
                  },
                  onChanged: onToggleGroup,
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: .start,
                    children: [
                      Text(_label(category), style: context.text.bodyStrong),
                      Text(
                        [
                          DownloadMessages.videoCount(indexes.length),
                          if (seconds > 0) DownloadMessages.totalLength(seconds),
                          if (chosen > 0) DownloadMessages.listSelected(chosen, indexes.length),
                        ].join(' · '),
                        style: context.text.caption.copyWith(color: colors.textSecondary),
                      ),
                    ],
                  ),
                ),
                AppIconButton(
                  icon: expanded.value ? Symbols.expand_less_rounded : Symbols.expand_more_rounded,
                  label: expanded.value ? DownloadMessages.hideVideos : DownloadMessages.showVideos,
                  size: 36,
                  onPressed: () => expanded.value = !expanded.value,
                ),
              ],
            ),
          ),
        ),
        AnimatedSize(
          duration: AppMotion.normal,
          curve: AppMotion.standard,
          alignment: .topCenter,
          child: !expanded.value
              ? const SizedBox(width: double.infinity)
              : Padding(
                  padding: const .only(left: AppSpacing.lg),
                  child: Column(
                    crossAxisAlignment: .stretch,
                    children: [
                      for (final index in visible)
                        ListEntryRow(
                          entry: entries[index],
                          selected: selected.contains(index),
                          onToggle: () => onToggleEntry(index),
                        ),
                      if (remaining > 0)
                        Align(
                          alignment: .centerLeft,
                          child: GhostButton(
                            label: DownloadMessages.showMore(remaining < _pageSize ? remaining : _pageSize),
                            onPressed: () => shown.value += _pageSize,
                          ),
                        ),
                    ],
                  ),
                ),
        ),
      ],
    );
  }

  static String _label(ListCategory category) => switch (category) {
    .under1Minute => DownloadMessages.under1Minute,
    .upTo5Minutes => DownloadMessages.upTo5Minutes,
    .upTo30Minutes => DownloadMessages.upTo30Minutes,
    .upTo1Hour => DownloadMessages.upTo1Hour,
    .upTo3Hours => DownloadMessages.upTo3Hours,
    .upTo4Hours => DownloadMessages.upTo4Hours,
    .over4Hours => DownloadMessages.over4Hours,
    .unknownLength => DownloadMessages.unknownLength,
    .shorts => DownloadMessages.shorts,
    .live => DownloadMessages.liveStreams,
  };
}
