import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_tool/domain/models/video_edit.dart';
import 'package:media_tool/domain/models/video_filter.dart';
import 'package:media_tool/ui/core/themes/app_spacing.dart';
import 'package:media_tool/ui/features/tools/views/video_editor/widgets/filter_tile.dart';

/// Every look on [clip]'s still: one row to swipe through when [compact], so
/// the video stays in view, else all at once.
class const FilterList({
  super.key,
  required final TimelineClip clip,
  required final bool compact,
  required final ValueChanged<VideoFilter> onSelected,
}) extends HookWidget {
  static const _tileWidth = 84.0;
  static const _rowHeight = 92.0;
  static const _step = _tileWidth + AppSpacing.sm;

  @override
  Widget build(BuildContext context) {
    // Opens with the clip's look in view, and one before it.
    final controller = useScrollController(
      initialScrollOffset: clip.filter.index < 2 ? 0 : (clip.filter.index - 1) * _step,
    );
    final tiles = [
      for (final filter in VideoFilter.values)
        SizedBox(
          width: _tileWidth,
          child: FilterTile(
            filter: filter,
            stillPath: clip.source.thumbnailPath,
            selected: filter == clip.filter,
            onTap: () => onSelected(filter),
          ),
        ),
    ];
    if (!compact) {
      return Wrap(alignment: .center, spacing: AppSpacing.sm, runSpacing: AppSpacing.md, children: tiles);
    }
    return SizedBox(
      height: MediaQuery.textScalerOf(context).scale(_rowHeight),
      child: ListView.separated(
        controller: controller,
        scrollDirection: .horizontal,
        itemCount: tiles.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (_, index) => tiles[index],
      ),
    );
  }
}
