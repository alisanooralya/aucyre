import 'dart:async';

import 'package:audio_service/audio_service.dart';

import 'playback_service.dart';

/// Menjembatani [Player] milik [PlaybackService] ke media session Android.
///
/// Notifikasi, layar kunci, dan tombol headset memanggil handler ini; state
/// media_kit disiarkan kembali lewat [playbackState] agar notifikasi mengikuti
/// kondisi pemutar yang sebenarnya.
class AucyreAudioHandler extends BaseAudioHandler with SeekHandler {
  AucyreAudioHandler(this._playback) {
    _subscriptions = [
      _playback.player.stream.playing.listen((_) => publishState()),
      _playback.player.stream.buffering.listen((_) => publishState()),
      _playback.player.stream.completed.listen((completed) {
        if (completed) publishState(completed: true);
      }),
    ];
  }

  final PlaybackService _playback;
  late final List<StreamSubscription<dynamic>> _subscriptions;
  MediaItem? _item;

  void setMediaItem(MediaItem item) {
    _item = item;
    mediaItem.add(item);
    queue.add([item]);
    publishState();
  }

  void publishState({bool completed = false}) {
    final player = _playback.player;
    final playing = player.state.playing && !completed;

    playbackState.add(
      PlaybackState(
        controls: [
          MediaControl.rewind,
          if (playing) MediaControl.pause else MediaControl.play,
          MediaControl.fastForward,
          MediaControl.stop,
        ],
        systemActions: const {MediaAction.seek},
        androidCompactActionIndices: const [0, 1, 3],
        processingState: completed
            ? AudioProcessingState.completed
            : player.state.buffering
                ? AudioProcessingState.buffering
                : _item == null
                    ? AudioProcessingState.idle
                    : AudioProcessingState.ready,
        playing: playing,
        updatePosition: player.state.position,
        bufferedPosition: player.state.buffer,
        speed: player.state.rate,
        queueIndex: 0,
      ),
    );
  }

  @override
  Future<void> play() => _playback.play();

  @override
  Future<void> pause() => _playback.pause();

  @override
  Future<void> seek(Duration position) => _playback.seek(position);

  @override
  Future<void> stop() => _playback.stop();

  Future<void> dispose() async {
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
  }
}
