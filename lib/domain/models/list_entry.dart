import 'package:equatable/equatable.dart';
import 'package:media_tool/domain/models/list_category.dart';

/// One video of a YouTube playlist or channel, from yt-dlp's flat listing
/// (no formats yet; each one is probed by its own download).
final class const ListEntry({
  required final String id,
  required final String url,
  required final String title,
  required final ListCategory category,
  final int? durationSeconds,
  final String? thumbnailUrl,
}) extends Equatable {
  @override
  List<Object?> get props => [id, url, title, category, durationSeconds, thumbnailUrl];
}
