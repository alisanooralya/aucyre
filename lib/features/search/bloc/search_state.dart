import '../models/search_result.dart';

sealed class SearchState {
  const SearchState({
    this.items = const [],
    this.nextPage,
  });

  final List<SearchResult> items;
  final Map<String, dynamic>? nextPage;

  bool get hasMore => nextPage != null;
}

final class SearchInitial extends SearchState {
  const SearchInitial();
}

final class SearchLoading extends SearchState {
  const SearchLoading();
}

final class SearchLoaded extends SearchState {
  const SearchLoaded({
    required super.items,
    required super.nextPage,
  });
}

final class SearchLoadingMore extends SearchState {
  const SearchLoadingMore({
    required super.items,
    required super.nextPage,
  });
}

final class SearchError extends SearchState {
  const SearchError(
    this.message, {
    super.items,
    super.nextPage,
  });

  final String message;
}
