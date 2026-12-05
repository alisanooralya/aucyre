import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:audio_session/audio_session.dart';
import 'package:media_kit/media_kit.dart' hide PlayerState;
import 'package:media_kit_video/media_kit_video.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../data/daos/watch_history_dao.dart';
import '../../data/video_id.dart';
import '../search/models/search_result.dart';
import 'audio_handler.dart';
import 'models/stream_info.dart';
import 'stream_selector.dart';

/// Pemutar global yang hidup selama aplikasi berjalan.
///
/// Halaman boleh dibuka/ditutup tanpa menghentikan audio: [player] dan
/// [controller] tidak pernah di-dispose di sini. Handler notifikasi, riwayat,
/// dan wakelock juga berada di sini agar tetap bekerja di background.
class PlaybackService {
  PlaybackService._() {
    player.stream.playing.listen(_onPlayingChanged);
    player.stream.completed.listen((completed) {
      if (completed) unawaited(player.pause());
    });
    // Timer dan subscription sengaja tidak disimpan/dibatalkan: service ini
    // hidup selama proses aplikasi, termasuk saat halaman ditutup.
    Timer.periodic(const Duration(seconds: 5), (_) {
      if (player.state.playing) unawaited(saveProgress());
    });
  }

  static final PlaybackService instance = PlaybackService._();

  static const int _resumeGraceMs = 10000;

  final Player player = Player();
  late final VideoController controller = VideoController(player);

  AucyreAudioHandler? _handler;
  WatchHistoryDao? _history;
  SearchVideo? _video;
  int _durationSeconds = -1;
  int _resumePositionMs = 0;
  String? _openedUrl;
  bool _switching = false;
  bool _sessionConfigured = false;

  void attachHandler(AucyreAudioHandler handler) {
    _handler = handler;
    final video = _video;
    if (video != null) handler.setMediaItem(_mediaItem(video));
  }

  void attachHistory(WatchHistoryDao dao) => _history = dao;

  /// Dipanggil dari halaman player sebelum blok memuat stream.
  Future<int> begin(SearchVideo video) async {
    _switching = true;
    await saveProgress();
    await pause();
    final (position, duration) = await _loadResume(video);
    _video = video;
    _durationSeconds = duration;
    _resumePositionMs = position;
    await saveProgress(positionMs: position);
    _switching = false;
    _publishMediaItem();
    return position;
  }

  Future<void> open({
    required StreamInfoData info,
    required StreamChoice choice,
  }) async {
    final url = choice.video.url;
    if (url.isEmpty || _openedUrl == url) return;
    _openedUrl = url;

    try {
      await player.setPlaylistMode(PlaylistMode.none);
      await player.open(Media(url));
      final audio = choice.audio;
      if (audio != null) {
        await player.setAudioTrack(
          AudioTrack.uri(
            audio.url,
            title: 'External audio',
            language: 'en',
          ),
        );
      }
    } catch (_) {
      final progressive = fallbackProgressive(info);
      if (progressive != null && progressive.video.url != _openedUrl) {
        _openedUrl = progressive.video.url;
        await player.open(Media(progressive.video.url));
      }
    }

    if (info.meta.duration > 0) _durationSeconds = info.meta.duration;
    if (_resumePositionMs > 0) {
      try {
        await player.seek(Duration(milliseconds: _resumePositionMs));
      } catch (_) {
        // Nelayang saat membuka ulang video yang sama.
      }
    }
    _publishMediaItem();
    await play();
  }

  Future<void> play() async {
    if (await _activateSession()) {
      await player.play();
    } else {
      // Audio focus ditolak (misalnya saat panggilan telepon).
      await player.pause();
    }
  }

  Future<void> pause() => player.pause();

  Future<void> seek(Duration position) => player.seek(position);

  Future<void> togglePlay() => player.state.playing ? pause() : play();

  Future<void> stop() async {
    await player.pause();
    await player.seek(Duration.zero);
  }

  Future<void> saveProgress({int? positionMs}) async {
    final video = _video;
    final dao = _history;
    if (video == null || dao == null) return;

    try {
      await dao.saveProgress(
        videoId: videoIdFromUrl(video.url),
        url: video.url,
        title: video.title,
        uploaderName: video.uploader,
        uploaderUrl: video.uploaderUrl,
        thumbnail: video.thumbnail,
        duration: _durationSeconds,
        positionMs: positionMs ?? player.state.position.inMilliseconds,
      );
    } catch (_) {
      // Riwayat lokal tidak boleh mengganggu pemutaran.
    }
  }

  Future<bool> _activateSession() async {
    if (!_sessionConfigured) {
      final session = await AudioSession.instance;
      await session.configure(AudioSessionConfiguration.music());
      _sessionConfigured = true;
    }
    final session = await AudioSession.instance;
    return session.setActive(true);
  }

  Future<(int position, int duration)> _loadResume(SearchVideo video) async {
    var position = 0;
    var duration = video.duration;
    final dao = _history;

    if (dao != null) {
      try {
        final row = await dao.findByVideoId(videoIdFromUrl(video.url));
        if (row != null) {
          if (row.duration > 0) duration = row.duration;
          final nearEnd = row.duration > 0 &&
              row.positionMs >= row.duration * 1000 - _resumeGraceMs;
          position = nearEnd ? 0 : row.positionMs;
        }
      } catch (_) {
        // Abaikan kegagalan baca riwayat.
      }
    }
    return (position, duration);
  }

  void _onPlayingChanged(bool playing) {
    unawaited(WakelockPlus.toggle(enable: playing));
    if (!playing && !_switching) unawaited(saveProgress());
  }

  void _publishMediaItem() {
    final video = _video;
    if (video == null) return;
    _handler?.setMediaItem(_mediaItem(video));
  }

  MediaItem _mediaItem(SearchVideo video) => MediaItem(
        id: video.url,
        title: video.title.isEmpty ? 'Aucyre' : video.title,
        artist: video.uploader,
        album: 'Aucyre',
        duration: Duration(seconds: _durationSeconds > 0 ? _durationSeconds : 0),
        artUri: video.thumbnail.isEmpty ? null : Uri.tryParse(video.thumbnail),
      );
}
