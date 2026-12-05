sealed class ChannelEvent {
  const ChannelEvent();
}

final class ChannelOpened extends ChannelEvent {
  const ChannelOpened(this.url);

  final String url;
}

final class ChannelLoadMore extends ChannelEvent {
  const ChannelLoadMore();
}
