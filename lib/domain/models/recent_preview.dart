import 'package:equatable/equatable.dart';
import 'package:media_tool/domain/models/media_kind.dart';
import 'package:media_tool/domain/models/site.dart';

/// A link whose preview loaded, kept so it can be opened again from the
/// Download screen. See docs/features/download.md.
final class const RecentPreview({
  required final String url,
  required final Site site,
  required final String title,
  final String? uploader,
  final String? thumbnailUrl,

  /// What the preview opened on: video, audio or photo.
  final MediaKind kind = .video,

  /// A YouTube playlist or channel.
  final bool isList = false,

  /// Videos in a list, or items in a post; null for a single video.
  final int? itemCount,
  required final DateTime openedAt,
}) extends Equatable {
  @override
  List<Object?> get props => [url, site, title, uploader, thumbnailUrl, kind, isList, itemCount, openedAt];
}
