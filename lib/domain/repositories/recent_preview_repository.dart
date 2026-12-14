import 'package:media_tool/core/types/types.dart';
import 'package:media_tool/domain/models/media_info.dart';
import 'package:media_tool/domain/models/media_kind.dart';
import 'package:media_tool/domain/models/recent_preview.dart';

/// Links whose preview loaded, kept on the device so they can be opened again.
abstract interface class RecentPreviewRepository {
  /// Every recent preview, newest first; updates on every change.
  StreamData<List<RecentPreview>> watch();

  /// Records that [url]'s preview loaded as [info], opened on [kind]. Keeps the newest 100.
  FutureVoid record(String url, MediaInfo info, MediaKind kind);

  FutureVoid remove(String url);

  FutureVoid clear();
}
