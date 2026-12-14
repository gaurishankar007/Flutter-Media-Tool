import 'package:intl/intl.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_tool/core/messages/app_messages.dart';
import 'package:media_tool/domain/models/recent_preview.dart';
import 'package:media_tool/ui/core/themes/app_spacing.dart';
import 'package:media_tool/ui/core/themes/theme.dart';
import 'package:media_tool/ui/core/ui/base/buttons/app_icon_button.dart';
import 'package:media_tool/ui/core/ui/base/media/media_thumbnail.dart';
import 'package:media_tool/ui/core/ui/base/media/site_badge.dart';

/// One recent preview: thumbnail, title, site · what it is · when. Tapping
/// opens its preview again; ✕ removes it from Recent.
class const RecentPreviewRow({
  super.key,
  required final RecentPreview preview,
  required final VoidCallback onOpen,
  required final VoidCallback onRemove,
}) extends StatelessWidget {
  static const _thumbnailWidth = 88.0;

  @override
  Widget build(BuildContext context) {
    final detail = [
      preview.site.label,
      switch (preview) {
        RecentPreview(isList: true, :final itemCount?) => DownloadMessages.videoCount(itemCount),
        RecentPreview(kind: .photo, :final itemCount?) => DownloadMessages.itemCount(itemCount),
        RecentPreview(kind: .audio) => DownloadMessages.audio,
        _ => DownloadMessages.video,
      },
      DownloadMessages.openedAgo(
        DateTime.now().difference(preview.openedAt),
        DateFormat.yMMMd().format(preview.openedAt),
      ),
    ].join(' · ');

    return InkWell(
      onTap: onOpen,
      borderRadius: AppRadius.mdAll,
      child: Padding(
        padding: const .symmetric(vertical: AppSpacing.xs),
        child: Row(
          spacing: AppSpacing.md,
          children: [
            SizedBox(
              width: _thumbnailWidth,
              child: MediaThumbnail(
                kind: preview.kind,
                image: preview.thumbnailUrl == null ? null : NetworkImage(preview.thumbnailUrl!),
                borderRadius: AppRadius.smAll,
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: .start,
                spacing: AppSpacing.xs,
                children: [
                  Text(preview.title, maxLines: 2, overflow: .ellipsis, style: context.text.label),
                  Row(
                    spacing: AppSpacing.xs + 2,
                    children: [
                      SiteBadge(site: preview.site, size: 16),
                      Expanded(
                        child: Text(
                          detail,
                          maxLines: 1,
                          overflow: .ellipsis,
                          style: context.text.caption.copyWith(color: context.colors.textSecondary),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            AppIconButton(
              icon: Symbols.close_rounded,
              label: DownloadMessages.removeRecent,
              onPressed: onRemove,
              size: 36,
            ),
          ],
        ),
      ),
    );
  }
}
