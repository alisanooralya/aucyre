sealed class PlaylistEvent {
  const PlaylistEvent();
}

final class PlaylistOpened extends PlaylistEvent {
  const PlaylistOpened(this.url);

  final String url;
}

final class PlaylistLoadMore extends PlaylistEvent {
  const PlaylistLoadMore();
}
