import '../../search/models/search_result.dart';
import '../../search/repository/search_repository.dart';
import '../models/home_feed.dart';

class HomeRepository {
  const HomeRepository([this._search = const SearchRepository()]);

  static const String query = 'trending';

  final SearchRepository _search;

  Future<HomeFeedPage> getTrending({
    Map<String, dynamic>? nextPage,
  }) async {
    final page = await _search.search(query: query, nextPage: nextPage);
    return HomeFeedPage(
      videos: page.items.whereType<SearchVideo>().toList(growable: false),
      nextPage: page.nextPage,
    );
  }
}
