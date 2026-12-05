import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_kit/media_kit.dart' hide PlayerState;
import 'package:media_kit_video/media_kit_video.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../data/daos/watch_history_dao.dart';
import '../data/database.dart';
import '../data/video_id.dart';
import '../features/player/bloc/player_bloc.dart';
import '../features/player/bloc/player_event.dart';
import '../features/player/bloc/player_state.dart';
import '../features/player/models/stream_info.dart';
import '../features/player/repository/stream_repository.dart';
import '../features/player/stream_selector.dart';
import '../features/search/models/search_result.dart';
import 'channel_page.dart';

class PlayerPage extends StatefulWidget {
  const PlayerPage({required this.video, super.key});

  final SearchVideo video;

  @override
  State<PlayerPage> createState() => _PlayerPageState();
}

class _PlayerPageState extends State<PlayerPage> {
  late SearchVideo _currentVideo = widget.video;

  void _playVideo(SearchVideo video) {
    setState(() => _currentVideo = video);
  }

  void _openChannel(String url) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ChannelPage(url: url)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_currentVideo.title)),
      body: BlocProvider(
        create: (_) => PlayerBloc(const StreamRepository()),
        child: _PlayerView(
          video: _currentVideo,
          onPlay: _playVideo,
          onChannelTap: _openChannel,
        ),
      ),
    );
  }
}

class _PlayerView extends StatefulWidget {
  const _PlayerView({
    required this.video,
    required this.onPlay,
    required this.onChannelTap,
  });

  final SearchVideo video;
  final void Function(SearchVideo) onPlay;
  final void Function(String) onChannelTap;

  @override
  State<_PlayerView> createState() => _PlayerViewState();
}

class _PlayerViewState extends State<_PlayerView> {
  static const int _resumeGraceMs = 10000;

  late final Player _player = Player();
  late final VideoController _controller = VideoController(_player);
  late final WatchHistoryDao _history =
      context.read<AppDatabase>().watchHistoryDao;
  StreamSubscription<bool>? _playingSubscription;
  StreamSubscription<bool>? _completedSubscription;
  Timer? _progressTimer;
  String? _openedUrl;
  String _currentVideoId = '';
  int _resumePositionMs = 0;
  int _durationSeconds = -1;
  bool _savingEnabled = false;
  Future<void>? _resumeFuture;

  @override
  void initState() {
    super.initState();
    _playingSubscription = _player.stream.playing.listen((playing) {
      WakelockPlus.toggle(enable: playing);
      if (!playing) unawaited(_saveCurrentProgress());
    });
    _completedSubscription = _player.stream.completed.listen((completed) {
      if (completed) _player.pause();
    });
    _progressTimer = Timer.periodic(
      const Duration(seconds: 5),
      (_) {
        if (_player.state.playing) unawaited(_saveCurrentProgress());
      },
    );
    _begin(widget.video);
    context.read<PlayerBloc>().add(PlayerStarted(widget.video.url));
  }

  @override
  void didUpdateWidget(covariant _PlayerView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.video.url != widget.video.url) {
      final previous = oldWidget.video;
      final position = _player.state.position.inMilliseconds;
      unawaited(_saveVideo(
        previous,
        positionMs: position,
        durationSeconds: _durationSeconds,
      ));
      _savingEnabled = false;
      _player.pause();
      _begin(widget.video);
      context.read<PlayerBloc>().add(PlayerStarted(widget.video.url));
    }
  }

  @override
  void dispose() {
    _progressTimer?.cancel();
    unawaited(_saveCurrentProgress());
    _playingSubscription?.cancel();
    _completedSubscription?.cancel();
    WakelockPlus.disable();
    _player.dispose();
    super.dispose();
  }

  void _begin(SearchVideo video) {
    _currentVideoId = videoIdFromUrl(video.url);
    _resumePositionMs = 0;
    _durationSeconds = video.duration;
    _resumeFuture = _loadResume(video);
  }

  Future<void> _loadResume(SearchVideo video) async {
    final id = videoIdFromUrl(video.url);
    var position = 0;
    var duration = video.duration;

    try {
      final row = await _history.findByVideoId(id);
      if (row != null) {
        if (row.duration > 0) duration = row.duration;
        final nearEnd = row.duration > 0 &&
            row.positionMs >= row.duration * 1000 - _resumeGraceMs;
        position = nearEnd ? 0 : row.positionMs;
      }
    } catch (_) {
      // History failures must not block playback.
    }

    if (!mounted || id != _currentVideoId) return;
    _resumePositionMs = position;
    _durationSeconds = duration;
    await _saveVideo(video, positionMs: position, durationSeconds: duration);
  }

  Future<void> _saveCurrentProgress() async {
    if (!_savingEnabled) return;
    final video = widget.video;
    if (videoIdFromUrl(video.url) != _currentVideoId) return;
    await _saveVideo(
      video,
      positionMs: _player.state.position.inMilliseconds,
      durationSeconds: _durationSeconds,
    );
  }

  Future<void> _saveVideo(
    SearchVideo video, {
    required int positionMs,
    required int durationSeconds,
  }) async {
    try {
      await _history.saveProgress(
        videoId: videoIdFromUrl(video.url),
        url: video.url,
        title: video.title,
        uploaderName: video.uploader,
        uploaderUrl: video.uploaderUrl,
        thumbnail: video.thumbnail,
        duration: durationSeconds,
        positionMs: positionMs,
      );
    } catch (_) {
      // Ignore local persistence errors.
    }
  }

  Future<void> _open(PlayerReady ready) async {
    final url = ready.choice.video.url;
    if (_openedUrl == url) return;
    _openedUrl = url;

    try {
      await _player.setPlaylistMode(PlaylistMode.none);
      await _player.open(Media(url));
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

    final openedUrl = _openedUrl;

    await _resumeFuture;
    if (!mounted || _openedUrl != openedUrl) return;

    if (ready.info.meta.duration > 0) {
      _durationSeconds = ready.info.meta.duration;
    }

    if (_resumePositionMs > 0) {
      try {
        await _player.seek(Duration(milliseconds: _resumePositionMs));
      } catch (_) {
        // Resuming is best effort.
      }
    }
    _savingEnabled = true;
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<PlayerBloc, PlayerState>(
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
          final meta = ready.info.meta;

          return ListView(
            padding: const EdgeInsets.all(12),
            children: [
              AspectRatio(
                aspectRatio: 16 / 9,
                child: Video(controller: _controller),
              ),
              const SizedBox(height: 12),
              _ExpandableText(
                text: meta.title.isEmpty ? widget.video.title : meta.title,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              _InfoRow(meta: meta),
              const SizedBox(height: 8),
              _UploaderRow(
                meta: meta,
                fallbackName: widget.video.uploader,
                onTap: meta.uploaderUrl.isEmpty
                    ? null
                    : () => widget.onChannelTap(meta.uploaderUrl),
              ),
              const SizedBox(height: 12),
              _Controls(player: _player),
              const SizedBox(height: 12),
              _Description(text: meta.description),
              if (ready.info.relatedItems.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(
                  'Related',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                for (final item in ready.info.relatedItems)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _RelatedTile(
                      item: item,
                      onPlay: widget.onPlay,
                      onChannelTap: widget.onChannelTap,
                    ),
                  ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _ExpandableText extends StatefulWidget {
  const _ExpandableText({required this.text, this.style});

  final String text;
  final TextStyle? style;

  @override
  State<_ExpandableText> createState() => _ExpandableTextState();
}

class _ExpandableTextState extends State<_ExpandableText> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.text,
          style: widget.style,
          maxLines: _expanded ? null : 2,
          overflow: _expanded ? TextOverflow.visible : TextOverflow.ellipsis,
        ),
        TextButton(
          onPressed: () => setState(() => _expanded = !_expanded),
          child: Text(_expanded ? 'Less' : 'More'),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.meta});

  final StreamMeta meta;

  @override
  Widget build(BuildContext context) {
    final parts = <String>[
      '${_formatCount(meta.views)} views',
      if (meta.uploadDate != null && meta.uploadDate!.isNotEmpty)
        meta.uploadDate!,
      if (meta.likeCount != null) '${_formatCount(meta.likeCount)} likes',
      if (meta.duration >= 0) _format(Duration(seconds: meta.duration)),
    ];

    return Wrap(
      spacing: 12,
      children: parts.map((part) => Text(part)).toList(growable: false),
    );
  }
}

class _UploaderRow extends StatelessWidget {
  const _UploaderRow({
    required this.meta,
    required this.fallbackName,
    required this.onTap,
  });

  final StreamMeta meta;
  final String fallbackName;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final avatar = meta.uploaderAvatar;
    final name = meta.uploader.isEmpty ? fallbackName : meta.uploader;

    return GlassContainer.card(
      padding: const EdgeInsets.all(8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundImage:
              avatar == null || avatar.isEmpty ? null : NetworkImage(avatar),
          child: avatar == null || avatar.isEmpty
              ? const Icon(Icons.person)
              : null,
        ),
        title: Text(name),
        subtitle: Text(
          meta.uploaderSubscribers == null
              ? 'Channel'
              : '${_formatCount(meta.uploaderSubscribers)} subscribers',
        ),
        trailing: meta.uploaderVerified
            ? const Icon(Icons.verified, size: 18)
            : null,
        onTap: onTap,
      ),
    );
  }
}

class _Description extends StatefulWidget {
  const _Description({required this.text});

  final String text;

  @override
  State<_Description> createState() => _DescriptionState();
}

class _DescriptionState extends State<_Description> {
  bool _expanded = false;

  static final RegExp _urlPattern = RegExp(r'https?://[^\s<>"\)\]]+');

  @override
  Widget build(BuildContext context) {
    final text = widget.text.trim();
    if (text.isEmpty) return const SizedBox.shrink();

    final spans = <InlineSpan>[];
    var cursor = 0;
    for (final match in _urlPattern.allMatches(text)) {
      if (match.start > cursor) {
        spans.add(TextSpan(text: text.substring(cursor, match.start)));
      }
      final url = match.group(0)!;
      spans.add(
        TextSpan(
          text: url,
          style: const TextStyle(
            color: Colors.blue,
            decoration: TextDecoration.underline,
          ),
          recognizer: TapGestureRecognizer()
            ..onTap = () => unawaited(
                  launchUrl(
                    Uri.parse(url),
                    mode: LaunchMode.externalApplication,
                  ),
                ),
        ),
      );
      cursor = match.end;
    }
    if (cursor < text.length) {
      spans.add(TextSpan(text: text.substring(cursor)));
    }

    return GlassContainer.card(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RichText(
            maxLines: _expanded ? null : 3,
            overflow: _expanded ? TextOverflow.visible : TextOverflow.ellipsis,
            text: TextSpan(
              style: Theme.of(context).textTheme.bodyMedium,
              children: spans,
            ),
          ),
          TextButton(
            onPressed: () => setState(() => _expanded = !_expanded),
            child: Text(_expanded ? 'Less' : 'More'),
          ),
        ],
      ),
    );
  }
}

class _RelatedTile extends StatelessWidget {
  const _RelatedTile({
    required this.item,
    required this.onPlay,
    required this.onChannelTap,
  });

  final SearchResult item;
  final void Function(SearchVideo) onPlay;
  final void Function(String) onChannelTap;

  @override
  Widget build(BuildContext context) {
    final subtitle = switch (item) {
      SearchVideo(:final uploader, :final duration) =>
        '$uploader · ${_format(Duration(seconds: duration))}',
      SearchChannel(:final subscribers) => '$subscribers subscribers',
      SearchPlaylist(:final uploader, :final videoCount) =>
        '$uploader · $videoCount videos',
    };

    return GlassContainer.card(
      padding: const EdgeInsets.all(8),
      child: ListTile(
        leading: _Thumbnail(url: item.thumbnail),
        title: Text(item.title, maxLines: 2, overflow: TextOverflow.ellipsis),
        subtitle: Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis),
        onTap: () {
          if (item case final SearchVideo video) {
            onPlay(video);
          } else if (item.url.isNotEmpty) {
            onChannelTap(item.url);
          }
        },
      ),
    );
  }
}

class _Thumbnail extends StatelessWidget {
  const _Thumbnail({required this.url});

  final String url;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 96,
      height: 56,
      child: url.isEmpty
          ? const Icon(Icons.image_not_supported)
          : Image.network(
              url,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => const Icon(Icons.image_not_supported),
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

String _formatCount(int? count) {
  if (count == null || count < 0) return '—';
  if (count >= 1000000) return '${(count / 1000000).toStringAsFixed(1)}M';
  if (count >= 1000) return '${(count / 1000).toStringAsFixed(1)}K';
  return '$count';
}

String _format(Duration duration) {
  final minutes = duration.inMinutes.toString().padLeft(2, '0');
  final seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');
  return '$minutes:$seconds';
}
