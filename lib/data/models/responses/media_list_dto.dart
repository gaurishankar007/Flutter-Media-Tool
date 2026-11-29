import 'package:media_tool/core/types/types.dart';

/// Which channel tab an entry came from.
enum ListTab { videos, shorts, live, other }

/// `yt-dlp -J --flat-playlist` of a YouTube playlist or channel. A channel's
/// main page nests its tabs (Videos, Live, Shorts) as playlists; a tab link
/// (`/@name/shorts`) or a playlist lists its videos directly.
/// See docs/engine/media_engine.md#playlists-and-channels.
final class const MediaListDto({
  required final String title,
  final String? uploader,
  final String? thumbnail,
  final List<ListEntryDto> entries = const [],
}) {
  factory fromJson(JsonMap json) {
    final entries = <ListEntryDto>[];
    final seen = <String>{};

    void collect(JsonMap playlist, ListTab tab) {
      for (final entry in (playlist['entries'] as List<dynamic>? ?? const []).whereType<JsonMap>()) {
        if (entry['_type'] == 'playlist') {
          collect(entry, _tabOf(entry));
          continue;
        }
        // Playlists listed on a channel's Playlists tab, Podcasts, …: not videos.
        if (entry['ie_key'] != 'Youtube') {
          continue;
        }
        final dto = ListEntryDto.fromJson(entry, tab: tab);
        // Upcoming and running streams can't be downloaded as a file.
        if (dto.liveStatus case 'is_upcoming' || 'is_live') {
          continue;
        }
        // A video can show up on more than one tab.
        if (seen.add(dto.id)) {
          entries.add(dto);
        }
      }
    }

    collect(json, _tabOf(json));
    return MediaListDto(
      title: (json['title'] ?? json['id'] ?? '') as String,
      uploader: (json['uploader'] ?? json['channel']) as String?,
      thumbnail: _bestThumbnail(json),
      entries: entries,
    );
  }

  static ListTab _tabOf(JsonMap playlist) {
    final url = (playlist['webpage_url'] ?? '') as String;
    return switch (Uri.tryParse(url)?.pathSegments.lastOrNull) {
      'shorts' => .shorts,
      'streams' => .live,
      'videos' => .videos,
      _ => .other,
    };
  }

  /// A channel's square avatar, else a playlist's largest thumbnail.
  static String? _bestThumbnail(JsonMap json) {
    final thumbnails = [
      for (final thumbnail in (json['thumbnails'] as List<dynamic>? ?? const []).whereType<JsonMap>())
        if (thumbnail['width'] != null) thumbnail,
    ];
    // Channels also list very wide banners; the avatar is the square one.
    final avatar = thumbnails.where((thumbnail) => thumbnail['width'] == thumbnail['height']).lastOrNull;
    return (avatar ?? thumbnails.lastOrNull)?['url'] as String? ?? json['thumbnail'] as String?;
  }
}

/// One flat entry: no formats, only what the list shows.
final class const ListEntryDto({
  required final String id,
  required final String url,
  required final String title,
  required final ListTab tab,
  final double? duration,
  final String? thumbnail,
  final String? liveStatus,
}) {
  factory fromJson(JsonMap json, {required ListTab tab}) {
    final id = (json['id'] ?? '') as String;
    final url = (json['url'] ?? 'https://www.youtube.com/watch?v=$id') as String;
    final thumbnails = (json['thumbnails'] as List<dynamic>? ?? const []).whereType<JsonMap>().toList();
    return ListEntryDto(
      id: id,
      url: url,
      title: (json['title'] ?? id) as String,
      // A Short found outside the Shorts tab (in a playlist) still has a /shorts/ link.
      tab: url.contains('/shorts/') ? .shorts : tab,
      duration: (json['duration'] as num?)?.toDouble(),
      // The smallest one is enough for a list row.
      thumbnail: thumbnails.firstOrNull?['url'] as String?,
      liveStatus: json['live_status'] as String?,
    );
  }
}
