sealed class SearchEvent {
  const SearchEvent();
}

final class SearchQueryChanged extends SearchEvent {
  const SearchQueryChanged(this.query);

  final String query;
}

final class SearchLoadMore extends SearchEvent {
  const SearchLoadMore();
}
