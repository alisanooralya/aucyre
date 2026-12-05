import '../../search/models/search_result.dart';

String _asString(dynamic value) => value?.toString() ?? '';

String? _asNullableString(dynamic value) => value?.toString();

List<SearchVideo> _videos(dynamic rawItems) {
  final items = rawItems as List<dynamic>? ?? const [];
  return items
      .map((item) => SearchResult.fromMap(Map<String, dynamic>.from(item as Map)))
      .whereType<SearchVideo>()
      .toList(growable: false);
}

Map<String, dynamic>? _nextPage(dynamic raw) => raw == null
    ? null
    : Map<String, dynamic>.from(raw as Map);

class PlaylistInfoData {
  const PlaylistInfoData({
    required this.name,
    required this.url,
    required this.uploader,
    required this.uploaderUrl,
    required this.videoCount,
    required this.videos,
    this.nextPage,
    this.thumbnail,
    this.banner,
    this.uploaderAvatar,
    this.description,
  });

  final String name;
  final String url;
  final String uploader;
  final String uploaderUrl;
  final int videoCount;
  final List<SearchVideo> videos;
  final Map<String, dynamic>? nextPage;
  final String? thumbnail;
  final String? banner;
  final String? uploaderAvatar;
  final String? description;

  bool get hasMore => nextPage != null;

  factory PlaylistInfoData.fromMap(Map<String, dynamic> map) => PlaylistInfoData(
        name: _asString(map['name']),
        url: _asString(map['url']),
        uploader: _asString(map['uploader']),
        uploaderUrl: _asString(map['uploaderUrl']),
        videoCount: int.tryParse(map['videoCount']?.toString() ?? '') ?? -1,
        videos: _videos(map['items']),
        nextPage: _nextPage(map['nextPage']),
        thumbnail: _asNullableString(map['thumbnail']),
        banner: _asNullableString(map['banner']),
        uploaderAvatar: _asNullableString(map['uploaderAvatar']),
        description: _asNullableString(map['description']),
      );
}

class PlaylistVideosPage {
  const PlaylistVideosPage({
    required this.items,
    required this.nextPage,
  });

  final List<SearchVideo> items;
  final Map<String, dynamic>? nextPage;

  bool get hasMore => nextPage != null;

  factory PlaylistVideosPage.fromMap(Map<String, dynamic> map) =>
      PlaylistVideosPage(
        items: _videos(map['items']),
        nextPage: _nextPage(map['nextPage']),
      );
}
