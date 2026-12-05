import '../../search/models/search_result.dart';

int _asInt(dynamic value) => int.tryParse(value?.toString() ?? '') ?? -1;

int? _asNullableInt(dynamic value) =>
    value == null ? null : int.tryParse(value.toString());

String _asString(dynamic value) => value?.toString() ?? '';

String? _asNullableString(dynamic value) =>
    value == null ? null : value.toString();

bool _asBool(dynamic value) => value == true || value?.toString() == 'true';

List<String> _asStringList(dynamic value) =>
    (value as List<dynamic>? ?? const [])
        .map((item) => item.toString())
        .toList(growable: false);

class StreamMeta {
  const StreamMeta({
    required this.title,
    required this.uploader,
    required this.uploaderUrl,
    required this.duration,
    required this.views,
    required this.thumbnail,
    required this.description,
    this.uploadDate,
    this.likeCount,
    this.category,
    this.tags = const [],
    this.uploaderAvatar,
    this.uploaderSubscribers,
    this.uploaderVerified = false,
  });

  final String title;
  final String uploader;
  final String uploaderUrl;
  final int duration;
  final int views;
  final String thumbnail;
  final String description;
  final String? uploadDate;
  final int? likeCount;
  final String? category;
  final List<String> tags;
  final String? uploaderAvatar;
  final int? uploaderSubscribers;
  final bool uploaderVerified;

  factory StreamMeta.fromMap(Map<String, dynamic> map) => StreamMeta(
        title: _asString(map['title']),
        uploader: _asString(map['uploader']),
        uploaderUrl: _asString(map['uploaderUrl']),
        duration: _asInt(map['duration']),
        views: _asInt(map['views']),
        thumbnail: _asString(map['thumbnail']),
        description: _asString(map['description']),
        uploadDate: _asNullableString(map['uploadDate']),
        likeCount: _asNullableInt(map['likeCount']),
        category: _asNullableString(map['category']),
        tags: _asStringList(map['tags']),
        uploaderAvatar: _asNullableString(map['uploaderAvatar']),
        uploaderSubscribers: _asNullableInt(map['uploaderSubscribers']),
        uploaderVerified: _asBool(map['uploaderVerified']),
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
    required this.relatedItems,
  });

  final StreamMeta meta;
  final List<VideoSource> videoStreams;
  final List<VideoSource> videoOnlyStreams;
  final List<AudioSource> audioStreams;
  final List<SearchResult> relatedItems;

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
      relatedItems: (map['relatedItems'] as List<dynamic>? ?? const [])
          .map((item) => SearchResult.fromMap(Map<String, dynamic>.from(item as Map)))
          .toList(growable: false),
    );
  }

  static List<VideoSource> _videos(dynamic raw) =>
      (raw as List<dynamic>? ?? const [])
          .map((item) => VideoSource.fromMap(Map<String, dynamic>.from(item as Map)))
          .toList(growable: false);
}
