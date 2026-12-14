import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:get_it/get_it.dart';
import 'package:media_tool/core/clients/database/tables/download_job_local.dart';
import 'package:media_tool/core/clients/database/tables/error_log_local.dart';
import 'package:media_tool/core/clients/database/tables/key_value_local.dart';
import 'package:media_tool/core/clients/database/tables/library_item_local.dart';
import 'package:media_tool/core/clients/database/tables/recent_preview_local.dart';
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

/// The app's one local database. See docs/core/local_database.md.
// Every change bumps schemaVersion with its own onUpgrade step and an exported
// snapshot in drift_schemas/.
@DriftDatabase(tables: [KeyValueLocal, ErrorLogLocal, LibraryItemLocal, DownloadJobLocal, RecentPreviewLocal])
final class AppDatabase([QueryExecutor? executor]) extends _$AppDatabase {
  this : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) => migrator.createAll(),
    onUpgrade: (migrator, from, to) async {
      // 1 → 2: recent previews.
      if (from < 2) {
        await migrator.createTable(recentPreviewLocal);
      }
    },
  );

  static QueryExecutor _openConnection() => driftDatabase(
    name: 'media_tool',
    native: const DriftNativeOptions(databaseDirectory: getApplicationSupportDirectory),
  );
}

/// Access to the [AppDatabase] singleton.
abstract final class AppDatabaseProvider {
  static AppDatabase get I => GetIt.I<AppDatabase>();

  static AppDatabase register() => GetIt.I.registerSingleton<AppDatabase>(AppDatabase());
}
