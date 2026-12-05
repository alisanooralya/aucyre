import 'models/stream_info.dart';

class StreamChoice {
  const StreamChoice({
    required this.video,
    required this.audio,
  });

  final VideoSource video;
  final AudioSource? audio;
}

StreamChoice? selectStreams(StreamInfoData info) {
  final videos = info.videoOnlyStreams.where(_isCompatible).toList()
    ..sort(_compareVideo);
  final audios = info.audioStreams.where((item) => item.url.isNotEmpty).toList()
    ..sort(_compareAudio);

  if (videos.isNotEmpty && audios.isNotEmpty) {
    return StreamChoice(video: videos.first, audio: audios.first);
  }
  return _progressive(info);
}

StreamChoice? fallbackProgressive(StreamInfoData info) => _progressive(info);

bool _isCompatible(VideoSource source) =>
    source.url.isNotEmpty && source.height > 0 && source.height <= 1080;

StreamChoice? _progressive(StreamInfoData info) {
  final videos = info.videoStreams.where(_isCompatible).toList()
    ..sort(_compareVideo);
  if (videos.isEmpty) return null;
  return StreamChoice(video: videos.first, audio: null);
}

int _compareVideo(VideoSource a, VideoSource b) =>
    _videoScore(b).compareTo(_videoScore(a));

int _compareAudio(AudioSource a, AudioSource b) =>
    _audioScore(b).compareTo(_audioScore(a));

int _videoScore(VideoSource source) {
  final codec = source.codec.toLowerCase();
  final codecBonus = codec.contains('avc') || codec.contains('h264')
      ? 2
      : codec.contains('vp9')
          ? 1
          : 0;
  return codecBonus * 10000 + source.height * 10 + (source.bitrate ~/ 1000);
}

int _audioScore(AudioSource source) {
  final codec = source.codec.toLowerCase();
  final codecBonus = codec.contains('mp4a') || codec.contains('aac')
      ? 2
      : codec.contains('opus')
          ? 1
          : 0;
  return codecBonus * 1000000 + source.effectiveBitrate;
}
