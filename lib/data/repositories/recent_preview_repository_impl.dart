import 'package:injectable/injectable.dart';
import 'package:media_tool/core/errors/error_handler.dart';
import 'package:media_tool/core/types/types.dart';
import 'package:media_tool/data/services/local/recent_preview_local_service.dart';
import 'package:media_tool/domain/models/media_info.dart';
import 'package:media_tool/domain/models/media_kind.dart';
import 'package:media_tool/domain/models/recent_preview.dart';
import 'package:media_tool/domain/repositories/recent_preview_repository.dart';

@LazySingleton(as: RecentPreviewRepository)
final class RecentPreviewRepositoryImpl({
  required final RecentPreviewLocalService _localService,
  required final ErrorHandler _errorHandler,
}) implements RecentPreviewRepository {
  static const _keep = 100;

  @override
  StreamData<List<RecentPreview>> watch() =>
      _errorHandler.executeStream(_localService.watchAll(), action: 'recentPreviews.watch');

  @override
  FutureVoid record(String url, MediaInfo info, MediaKind kind) => _localService.save(
    RecentPreview(
      url: url,
      site: info.site,
      title: info.title,
      uploader: info.uploader,
      thumbnailUrl: info.thumbnailUrl ?? info.postMedia.firstOrNull?.previewUrl,
      kind: kind,
      isList: info.isList,
      itemCount: switch (info) {
        MediaInfo(isList: true) => info.entries.length,
        MediaInfo(hasPostMedia: true) => info.postMedia.length,
        _ => null,
      },
      openedAt: DateTime.now(),
    ),
    keep: _keep,
  );

  @override
  FutureVoid remove(String url) => _localService.delete(url);

  @override
  FutureVoid clear() => _localService.deleteAll();
}
