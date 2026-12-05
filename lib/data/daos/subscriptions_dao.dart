import 'package:drift/drift.dart';

import '../database.dart';

part 'subscriptions_dao.g.dart';

@DriftAccessor(tables: [Subscriptions])
class SubscriptionsDao extends DatabaseAccessor<AppDatabase>
    with _$SubscriptionsDaoMixin {
  SubscriptionsDao(super.attachedDatabase);

  Stream<List<Subscription>> watchAll() {
    return (select(subscriptions)
          ..orderBy([(row) => OrderingTerm.desc(row.subscribedAt)]))
        .watch();
  }

  Stream<Subscription?> watchByUrl(String channelUrl) {
    return (select(subscriptions)
          ..where((row) => row.channelUrl.equals(channelUrl)))
        .watchSingleOrNull();
  }

  Future<void> subscribe({
    required String channelUrl,
    required String name,
    String? avatar,
  }) async {
    await into(subscriptions).insertOnConflictUpdate(
      SubscriptionsCompanion.insert(
        channelUrl: channelUrl,
        name: name,
        avatar: Value(avatar),
        subscribedAt: DateTime.now(),
      ),
    );
  }

  Future<void> unsubscribe(String channelUrl) async {
    await (delete(subscriptions)
          ..where((row) => row.channelUrl.equals(channelUrl)))
        .go();
  }
}
