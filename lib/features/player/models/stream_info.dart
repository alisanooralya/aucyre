int _asInt(dynamic value) => int.tryParse(value?.toString() ?? '') ?? -1;

String _asString(dynamic value) => value?.toString() ?? '';

class StreamMeta {
  const StreamMeta({
    required this.title,
    required this.uploader,
    required this.uploaderUrl,
    required this.duration,
    required this.views,
    required this.thumbnail,
    required this.description,
  });

  final String title;
  final String uploader;
  final String uploaderUrl;
  final int duration;
  final int views;
  final String thumbnail;
  final String description;

  factory StreamMeta.fromMap(Map<String, dynamic> map) => StreamMeta(
        title: _asString(map['title']),
        uploader: _asString(map['uploader']),
        uploaderUrl: _asString(map['uploaderUrl']),
        duration: _asInt(map['duration']),
        views: _asInt(map['views']),
        thumbnail: _asString(map['thumbnail']),
        description: _asString(map['description']),
      );
}

class VideoSource {
  const VideoSource({
    required this.url,
    required this.resolution,
    required this.format,
    required this.codec,
    required this.bitrate,
  });

  final String url;
  final String resolution;
  final String format;
  final String codec;
  final int bitrate;

  int get height {
    final match = RegExp(r'(\d+)').firstMatch(resolution);
    return match == null ? 0 : int.tryParse(match.group(1)!) ?? 0;
  }

  factory VideoSource.fromMap(Map<String, dynamic> map) => VideoSource(
        url: _asString(map['url']),
        resolution: _asString(map['resolution']),
        format: _asString(map['format']),
        codec: _asString(map['codec']),
        bitrate: _asInt(map['bitrate']),
      );
}

class AudioSource {
  const AudioSource({
    required this.url,
    required this.bitrate,
    required this.averageBitrate,
    required this.format,
    required this.codec,
  });

  final String url;
  final int bitrate;
  final int averageBitrate;
  final String format;
  final String codec;

  int get effectiveBitrate => averageBitrate > 0 ? averageBitrate : bitrate;

  factory AudioSource.fromMap(Map<String, dynamic> map) => AudioSource(
        url: _asString(map['url']),
        bitrate: _asInt(map['bitrate']),
        averageBitrate: _asInt(map['averageBitrate']),
        format: _asString(map['format']),
        codec: _asString(map['codec']),
      );
}

class StreamInfoData {
  const StreamInfoData({
    required this.meta,
    required this.videoStreams,
    required this.videoOnlyStreams,
    required this.audioStreams,
  });

  final StreamMeta meta;
  final List<VideoSource> videoStreams;
  final List<VideoSource> videoOnlyStreams;
  final List<AudioSource> audioStreams;

  factory StreamInfoData.fromMap(Map<String, dynamic> map) {
    final rawMeta = map['metadata'];
    return StreamInfoData(
      meta: rawMeta is Map
          ? StreamMeta.fromMap(Map<String, dynamic>.from(rawMeta))
          : const StreamMeta(
              title: '',
              uploader: '',
              uploaderUrl: '',
              duration: -1,
              views: -1,
              thumbnail: '',
              description: '',
            ),
      videoStreams: _videos(map['videoStreams']),
      videoOnlyStreams: _videos(map['videoOnlyStreams']),
      audioStreams: (map['audioStreams'] as List<dynamic>? ?? const [])
          .map((item) => AudioSource.fromMap(Map<String, dynamic>.from(item as Map)))
          .toList(growable: false),
    );
  }

  static List<VideoSource> _videos(dynamic raw) =>
      (raw as List<dynamic>? ?? const [])
          .map((item) => VideoSource.fromMap(Map<String, dynamic>.from(item as Map)))
          .toList(growable: false);
}
