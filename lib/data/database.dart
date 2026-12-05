import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'daos/search_history_dao.dart';
import 'daos/subscriptions_dao.dart';
import 'daos/watch_history_dao.dart';

part 'database.g.dart';

class WatchHistory extends Table {
  TextColumn get videoId => text()();
  TextColumn get url => text()();
  TextColumn get title => text()();
  TextColumn get uploaderName => text()();
  TextColumn get uploaderUrl => text()();
  TextColumn get thumbnail => text()();
  IntColumn get duration => integer().withDefault(const Constant(-1))();
  IntColumn get positionMs => integer().withDefault(const Constant(0))();
  DateTimeColumn get watchedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {videoId};
}

class SearchHistory extends Table {
  TextColumn get keyword => text()();
  DateTimeColumn get searchedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {keyword};
}

class Subscriptions extends Table {
  TextColumn get channelUrl => text()();
  TextColumn get name => text()();
  TextColumn get avatar => text().nullable()();
  DateTimeColumn get subscribedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {channelUrl};
}

@DriftDatabase(
  tables: [WatchHistory, SearchHistory, Subscriptions],
  daos: [WatchHistoryDao, SearchHistoryDao, SubscriptionsDao],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
      : super(executor ?? driftDatabase(name: 'aucyre'));

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
        },
        onUpgrade: (m, from, to) async {
          // Increment schemaVersion and migrate here when the schema changes.
        },
      );
}
