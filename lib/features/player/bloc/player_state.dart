import '../models/stream_info.dart';
import '../stream_selector.dart';

sealed class PlayerState {
  const PlayerState();
}

final class PlayerInitial extends PlayerState {
  const PlayerInitial();
}

final class PlayerLoading extends PlayerState {
  const PlayerLoading();
}

final class PlayerReady extends PlayerState {
  const PlayerReady({
    required this.info,
    required this.choice,
  });

  final StreamInfoData info;
  final StreamChoice choice;
}

final class PlayerError extends PlayerState {
  const PlayerError(this.message);

  final String message;
}
