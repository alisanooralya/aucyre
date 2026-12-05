import 'package:drift/drift.dart';

import '../database.dart';

part 'watch_history_dao.g.dart';

@DriftAccessor(tables: [WatchHistory])
class WatchHistoryDao extends DatabaseAccessor<AppDatabase>
    with _$WatchHistoryDaoMixin {
  WatchHistoryDao(super.attachedDatabase);

  Stream<List<WatchHistoryData>> watchRecent({int limit = 5}) {
    return (select(watchHistory)
          ..orderBy([(row) => OrderingTerm.desc(row.watchedAt)])
          ..limit(limit))
        .watch();
  }

  Stream<List<WatchHistoryData>> watchAll() {
    return (select(watchHistory)
          ..orderBy([(row) => OrderingTerm.desc(row.watchedAt)]))
        .watch();
  }

  Future<WatchHistoryData?> findByVideoId(String videoId) {
    return (select(watchHistory)
          ..where((row) => row.videoId.equals(videoId)))
        .getSingleOrNull();
  }

  Future<void> saveProgress({
    required String videoId,
    required String url,
    required String title,
    required String uploaderName,
    required String uploaderUrl,
    required String thumbnail,
    required int duration,
    required int positionMs,
  }) async {
    await into(watchHistory).insertOnConflictUpdate(
      WatchHistoryCompanion.insert(
        videoId: videoId,
        url: url,
        title: title,
        uploaderName: uploaderName,
        uploaderUrl: uploaderUrl,
        thumbnail: thumbnail,
        duration: Value(duration),
        positionMs: Value(positionMs),
        watchedAt: DateTime.now(),
      ),
    );
  }

  Future<void> deleteOne(String videoId) async {
    await (delete(watchHistory)
          ..where((row) => row.videoId.equals(videoId)))
        .go();
  }

  Future<void> deleteAll() async {
    await delete(watchHistory).go();
  }
}
