import 'package:drift/drift.dart';

/// Links whose preview loaded, newest first, so they can be opened again.
/// Added in schema 2. The newest 100 are kept.
class RecentPreviewLocal extends Table {
  @override
  String get tableName => 'recent_preview';

  @override
  Set<Column<Object>> get primaryKey => {url};

  /// The link as previewed; opening the same link again moves it to the top.
  TextColumn get url => text()();

  /// Site name.
  TextColumn get site => text()();
  TextColumn get title => text()();
  TextColumn get uploader => text().nullable()();
  TextColumn get thumbnailUrl => text().nullable()();

  /// MediaKind name the preview opened on (video / audio / photo).
  TextColumn get kind => text()();

  /// A playlist or channel.
  BoolColumn get isList => boolean().withDefault(const Constant(false))();

  /// Videos in a list, or items in a post.
  IntColumn get itemCount => integer().nullable()();
  DateTimeColumn get openedAt => dateTime()();
}
