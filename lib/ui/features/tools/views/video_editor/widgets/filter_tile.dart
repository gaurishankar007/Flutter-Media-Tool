import 'package:material_ui/material_ui.dart';
import 'package:media_tool/core/messages/app_messages.dart';
import 'package:media_tool/domain/models/video_filter.dart';
import 'package:media_tool/ui/core/themes/app_spacing.dart';
import 'package:media_tool/ui/core/themes/theme.dart';
import 'package:media_tool/ui/core/utils/local_media.dart';
import 'package:media_tool/ui/features/tools/views/video_editor/widgets/filtered_picture.dart';

/// One look, shown on the clip's own still.
class const FilterTile({
  super.key,
  required final VideoFilter filter,
  required final String? stillPath,
  required final bool selected,
  required final VoidCallback onTap,
}) extends StatelessWidget {
  static const _ratio = 4 / 3;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      button: true,
      selected: selected,
      label: ToolsMessages.filterName(filter),
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: .opaque,
        child: Column(
          mainAxisSize: .min,
          spacing: AppSpacing.xs,
          children: [
            AspectRatio(
              aspectRatio: _ratio,
              child: Container(
                clipBehavior: .antiAlias,
                decoration: BoxDecoration(borderRadius: AppRadius.smAll, color: colors.surfaceRaised),
                foregroundDecoration: BoxDecoration(
                  borderRadius: AppRadius.smAll,
                  border: .all(color: selected ? colors.primaryText : colors.outline, width: selected ? 2 : 1),
                ),
                child: switch (stillPath) {
                  final path? => FilteredPicture(
                    filter: filter,
                    child: Image(
                      image: LocalMedia.image(path),
                      fit: .cover,
                      errorBuilder: (_, _, _) => const SizedBox.shrink(),
                    ),
                  ),
                  null => null,
                },
              ),
            ),
            Text(
              ToolsMessages.filterName(filter),
              maxLines: 1,
              overflow: .ellipsis,
              style: context.text.caption.copyWith(color: selected ? colors.primaryText : colors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
