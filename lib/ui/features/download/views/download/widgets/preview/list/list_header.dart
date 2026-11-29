import 'package:material_ui/material_ui.dart';
import 'package:media_tool/core/messages/app_messages.dart';
import 'package:media_tool/domain/models/media_info.dart';
import 'package:media_tool/ui/core/themes/app_spacing.dart';
import 'package:media_tool/ui/core/themes/theme.dart';
import 'package:media_tool/ui/core/ui/base/media/media_thumbnail.dart';
import 'package:media_tool/ui/core/ui/base/media/site_badge.dart';

/// A playlist / channel: its avatar or cover, title, and uploader · site · count.
class const ListHeader({super.key, required final MediaInfo info}) extends StatelessWidget {
  static const _thumbnailSize = 72.0;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: AppSpacing.md,
      children: [
        SizedBox.square(
          dimension: _thumbnailSize,
          child: MediaThumbnail(
            kind: .video,
            image: info.thumbnailUrl == null ? null : NetworkImage(info.thumbnailUrl!),
            aspectRatio: 1,
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: .start,
            spacing: AppSpacing.xs,
            children: [
              Text(info.title, maxLines: 2, overflow: .ellipsis, style: context.text.headline),
              Row(
                spacing: AppSpacing.sm,
                children: [
                  SiteBadge(site: info.site, size: 18),
                  Expanded(
                    child: Text(
                      [?info.uploader, DownloadMessages.videoCount(info.entries.length)].join(' · '),
                      maxLines: 1,
                      overflow: .ellipsis,
                      style: context.text.label.copyWith(color: context.colors.textSecondary),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
