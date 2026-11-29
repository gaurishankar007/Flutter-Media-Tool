import 'package:material_ui/material_ui.dart';
import 'package:media_tool/core/utils/format_utils.dart';
import 'package:media_tool/domain/models/list_entry.dart';
import 'package:media_tool/ui/core/themes/app_spacing.dart';
import 'package:media_tool/ui/core/themes/theme.dart';
import 'package:media_tool/ui/core/ui/base/media/media_thumbnail.dart';
import 'package:media_tool/ui/features/download/views/download/widgets/preview/list/list_checkbox.dart';

/// One playlist / channel video: checkbox, thumbnail with its length, title.
/// Tapping anywhere toggles it.
class const ListEntryRow({
  super.key,
  required final ListEntry entry,
  required final bool selected,
  required final VoidCallback onToggle,
}) extends StatelessWidget {
  static const _thumbnailWidth = 88.0;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: InkWell(
        onTap: onToggle,
        borderRadius: AppRadius.mdAll,
        child: Padding(
          padding: const .symmetric(vertical: AppSpacing.xs),
          child: Row(
            spacing: AppSpacing.sm,
            children: [
              ListCheckbox(value: selected, onChanged: onToggle),
              SizedBox(
                width: _thumbnailWidth,
                child: MediaThumbnail(
                  kind: .video,
                  image: entry.thumbnailUrl == null ? null : NetworkImage(entry.thumbnailUrl!),
                  duration: entry.durationSeconds == null ? null : FormatUtils.duration(entry.durationSeconds!),
                  borderRadius: AppRadius.smAll,
                ),
              ),
              Expanded(
                child: Text(entry.title, maxLines: 2, overflow: .ellipsis, style: context.text.label),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
