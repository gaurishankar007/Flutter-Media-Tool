import 'package:drift/drift.dart';
import 'package:injectable/injectable.dart';
import 'package:media_tool/core/clients/database/app_database.dart';
import 'package:media_tool/core/data/states/data_state.dart';
import 'package:media_tool/core/errors/error_handler.dart';
import 'package:media_tool/core/types/types.dart';
import 'package:media_tool/domain/models/media_kind.dart';
import 'package:media_tool/domain/models/recent_preview.dart';
import 'package:media_tool/domain/models/site.dart';

abstract interface class RecentPreviewLocalService {
  /// Every recent preview, newest first.
  Stream<List<RecentPreview>> watchAll();

  /// Inserts or replaces [preview] (by URL), then drops all but the newest [keep].
  FutureVoid save(RecentPreview preview, {required int keep});

  FutureVoid delete(String url);

  FutureVoid deleteAll();
}

@LazySingleton(as: RecentPreviewLocalService)
final class RecentPreviewLocalServiceImpl({
  required final AppDatabase _database,
  required final ErrorHandler _errorHandler,
}) implements RecentPreviewLocalService {
  @override
  Stream<List<RecentPreview>> watchAll() {
    final table = _database.recentPreviewLocal;
    final statement = table.select()..orderBy([(t) => OrderingTerm.desc(t.openedAt)]);
    return statement.watch().map((rows) => rows.map(_toPreview).toList());
  }

  @override
  FutureVoid save(RecentPreview preview, {required int keep}) =>
      _errorHandler.execute(action: 'recentPreviews.save', () async {
        final table = _database.recentPreviewLocal;
        final row = RecentPreviewLocalCompanion.insert(
          url: preview.url,
          site: preview.site.name,
          title: preview.title,
          uploader: Value(preview.uploader),
          thumbnailUrl: Value(preview.thumbnailUrl),
          kind: preview.kind.name,
          isList: Value(preview.isList),
          itemCount: Value(preview.itemCount),
          openedAt: preview.openedAt,
        );
        final newest = table.selectOnly()
          ..addColumns([table.url])
          ..orderBy([OrderingTerm.desc(table.openedAt)])
          ..limit(keep);
        await _database.transaction(() async {
          await table.insertOnConflictUpdate(row);
          await (table.delete()..where((t) => t.url.isInQuery(newest).not())).go();
        });
        return const SuccessState.nil();
      });

  @override
  FutureVoid delete(String url) => _errorHandler.execute(action: 'recentPreviews.delete', () async {
    final table = _database.recentPreviewLocal;
    await (table.delete()..where((t) => t.url.equals(url))).go();
    return const SuccessState.nil();
  });

  @override
  FutureVoid deleteAll() => _errorHandler.execute(action: 'recentPreviews.deleteAll', () async {
    await _database.recentPreviewLocal.deleteAll();
    return const SuccessState.nil();
  });

  static RecentPreview _toPreview(RecentPreviewLocalData row) => RecentPreview(
    url: row.url,
    site: Site.values.asNameMap()[row.site] ?? .youtube,
    title: row.title,
    uploader: row.uploader,
    thumbnailUrl: row.thumbnailUrl,
    kind: MediaKind.values.asNameMap()[row.kind] ?? .video,
    isList: row.isList,
    itemCount: row.itemCount,
    openedAt: row.openedAt,
  );
}
