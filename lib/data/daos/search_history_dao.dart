import 'package:drift/drift.dart';

import '../database.dart';

part 'search_history_dao.g.dart';

@DriftAccessor(tables: [SearchHistory])
class SearchHistoryDao extends DatabaseAccessor<AppDatabase>
    with _$SearchHistoryDaoMixin {
  SearchHistoryDao(super.attachedDatabase);

  Stream<List<SearchHistoryData>> watchRecent({int limit = 20}) {
    return (select(searchHistory)
          ..orderBy([(row) => OrderingTerm.desc(row.searchedAt)])
          ..limit(limit))
        .watch();
  }

  Future<void> record(String keyword) async {
    final trimmed = keyword.trim();
    if (trimmed.isEmpty) return;

    await into(searchHistory).insertOnConflictUpdate(
      SearchHistoryCompanion.insert(
        keyword: trimmed,
        searchedAt: DateTime.now(),
      ),
    );
  }

  Future<void> deleteOne(String keyword) async {
    await (delete(searchHistory)
          ..where((row) => row.keyword.equals(keyword)))
        .go();
  }

  Future<void> deleteAll() async {
    await delete(searchHistory).go();
  }
}
