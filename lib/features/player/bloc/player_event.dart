sealed class PlayerEvent {
  const PlayerEvent();
}

final class PlayerStarted extends PlayerEvent {
  const PlayerStarted(this.url);

  final String url;
}
