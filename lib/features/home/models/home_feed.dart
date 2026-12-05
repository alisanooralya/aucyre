import '../../search/models/search_result.dart';

class HomeFeedPage {
  const HomeFeedPage({
    required this.videos,
    required this.nextPage,
  });

  final List<SearchVideo> videos;
  final Map<String, dynamic>? nextPage;

  bool get hasMore => nextPage != null;
}
