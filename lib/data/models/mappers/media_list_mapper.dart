import 'package:media_tool/data/models/responses/media_list_dto.dart';
import 'package:media_tool/domain/models/list_category.dart';
import 'package:media_tool/domain/models/list_entry.dart';
import 'package:media_tool/domain/models/media_info.dart';
import 'package:media_tool/domain/models/site.dart';

/// A flat playlist / channel listing → [MediaInfo] with [MediaInfo.entries],
/// each video in its category (length bucket, Shorts or Live).
abstract final class MediaListMapper {
  static MediaInfo fromDto(MediaListDto dto, {required String url, required Site site}) => MediaInfo(
    url: url,
    site: site,
    title: dto.title,
    uploader: dto.uploader,
    thumbnailUrl: dto.thumbnail,
    entries: [
      for (final entry in dto.entries)
        ListEntry(
          id: entry.id,
          url: entry.url,
          title: entry.title,
          durationSeconds: entry.duration?.round(),
          thumbnailUrl: entry.thumbnail,
          category: switch (entry.tab) {
            .shorts => ListCategory.shorts,
            .live => ListCategory.live,
            _ => ListCategory.byLength(entry.duration?.round()),
          },
        ),
    ],
  );
}
