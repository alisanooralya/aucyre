import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_kit/media_kit.dart' hide PlayerState;
import 'package:media_kit_video/media_kit_video.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../features/player/bloc/player_bloc.dart';
import '../features/player/bloc/player_event.dart';
import '../features/player/bloc/player_state.dart';
import '../features/player/repository/stream_repository.dart';
import '../features/player/stream_selector.dart';
import '../features/search/models/search_result.dart';

class PlayerPage extends StatelessWidget {
  const PlayerPage({required this.video, super.key});

  final SearchVideo video;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PlayerBloc(const StreamRepository()),
      child: _PlayerView(video: video),
    );
  }
}

class _PlayerView extends StatefulWidget {
  const _PlayerView({required this.video});

  final SearchVideo video;

  @override
  State<_PlayerView> createState() => _PlayerViewState();
}

class _PlayerViewState extends State<_PlayerView> {
  late final Player _player = Player();
  late final VideoController _controller = VideoController(_player);
  StreamSubscription<bool>? _playingSubscription;
  StreamSubscription<bool>? _completedSubscription;
  String? _openedUrl;

  @override
  void initState() {
    super.initState();
    _playingSubscription = _player.stream.playing.listen((playing) {
      WakelockPlus.toggle(enable: playing);
    });
    // A video-only source can restart without reloading its external audio
    // track. Stop on completion instead of looping silently.
    _completedSubscription = _player.stream.completed.listen((completed) {
      if (completed) _player.pause();
    });
    context.read<PlayerBloc>().add(PlayerStarted(widget.video.url));
  }

  @override
  void dispose() {
    _playingSubscription?.cancel();
    _completedSubscription?.cancel();
    WakelockPlus.disable();
    _player.dispose();
    super.dispose();
  }

  Future<void> _open(PlayerReady ready) async {
    if (_openedUrl == ready.choice.video.url) return;
    _openedUrl = ready.choice.video.url;

    try {
      await _player.setPlaylistMode(PlaylistMode.none);
      await _player.open(Media(ready.choice.video.url));
      final audio = ready.choice.audio;
      if (audio != null) {
        await _player.setAudioTrack(
          AudioTrack.uri(
            audio.url,
            title: 'External audio',
            language: 'en',
          ),
        );
      }
    } catch (_) {
      final progressive = fallbackProgressive(ready.info);
      if (progressive != null && progressive.video.url != _openedUrl) {
        _openedUrl = progressive.video.url;
        await _player.open(Media(progressive.video.url));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.video.title)),
      body: BlocListener<PlayerBloc, PlayerState>(
        listenWhen: (previous, current) => current is PlayerReady,
        listener: (context, state) => _open(state as PlayerReady),
        child: BlocBuilder<PlayerBloc, PlayerState>(
          builder: (context, state) {
            if (state is PlayerInitial || state is PlayerLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state is PlayerError) {
              return Center(child: Text(state.message));
            }

            final ready = state as PlayerReady;
            return ListView(
              padding: const EdgeInsets.all(12),
              children: [
                AspectRatio(
                  aspectRatio: 16 / 9,
                  child: Video(controller: _controller),
                ),
                const SizedBox(height: 12),
                Text(
                  ready.info.meta.title.isEmpty
                      ? widget.video.title
                      : ready.info.meta.title,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  ready.info.meta.uploader.isEmpty
                      ? widget.video.uploader
                      : ready.info.meta.uploader,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 12),
                _Controls(player: _player),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Controls extends StatelessWidget {
  const _Controls({required this.player});

  final Player player;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<bool>(
      stream: player.stream.playing,
      initialData: false,
      builder: (context, playing) {
        return Row(
          children: [
            IconButton(
              onPressed: () => player.playOrPause(),
              icon: Icon(
                playing.data == true ? Icons.pause : Icons.play_arrow,
              ),
            ),
            Expanded(
              child: StreamBuilder<Duration>(
                stream: player.stream.position,
                initialData: Duration.zero,
                builder: (context, position) {
                  final duration = player.state.duration;
                  final max = duration.inMilliseconds > 0
                      ? duration.inMilliseconds.toDouble()
                      : 1.0;
                  final value = (position.data?.inMilliseconds ?? 0)
                      .clamp(0, max)
                      .toDouble();

                  return Column(
                    children: [
                      Slider(
                        value: value,
                        max: max,
                        onChanged: (next) {
                          player.seek(Duration(milliseconds: next.toInt()));
                        },
                      ),
                      Text(
                        '${_format(position.data ?? Duration.zero)} / '
                        '${_format(duration)}',
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

String _format(Duration duration) {
  final minutes = duration.inMinutes.toString().padLeft(2, '0');
  final seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');
  return '$minutes:$seconds';
}
