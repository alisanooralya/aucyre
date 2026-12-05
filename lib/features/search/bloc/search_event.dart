sealed class SearchEvent {
  const SearchEvent();
}

final class SearchQueryChanged extends SearchEvent {
  const SearchQueryChanged(this.query);

  final String query;
}

final class SearchSubmitted extends SearchEvent {
  const SearchSubmitted(this.query);

  final String query;
}

final class SearchLoadMore extends SearchEvent {
  const SearchLoadMore();
}

final class SearchHistoryDeleted extends SearchEvent {
  const SearchHistoryDeleted(this.keyword);

  final String keyword;
}

final class SearchHistoryCleared extends SearchEvent {
  const SearchHistoryCleared();
}
