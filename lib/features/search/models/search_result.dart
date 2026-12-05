int _asInt(dynamic value) => int.tryParse(value.toString()) ?? -1;

String _asString(dynamic value) => value?.toString() ?? '';

sealed class SearchResult {
  const SearchResult({
    required this.url,
    required this.title,
    required this.thumbnail,
  });

  final String url;
  final String title;
  final String thumbnail;

  factory SearchResult.fromMap(Map<String, dynamic> map) {
    return switch (map['type']) {
      'video' => SearchVideo(
          url: _asString(map['url']),
          title: _asString(map['title']),
          thumbnail: _asString(map['thumbnail']),
          uploader: _asString(map['uploader']),
          uploaderUrl: _asString(map['uploaderUrl']),
          duration: _asInt(map['duration']),
          views: _asInt(map['views']),
          uploaded: _asString(map['uploaded']),
        ),
      'channel' => SearchChannel(
          url: _asString(map['url']),
          title: _asString(map['name']),
          thumbnail: _asString(map['thumbnail']),
          subscribers: _asInt(map['subscribers']),
          description: _asString(map['description']),
        ),
      'playlist' => SearchPlaylist(
          url: _asString(map['url']),
          title: _asString(map['title']),
          thumbnail: _asString(map['thumbnail']),
          uploader: _asString(map['uploader']),
          videoCount: _asInt(map['videoCount']),
        ),
      _ => throw const FormatException('Unknown search result type'),
    };
  }
}

final class SearchVideo extends SearchResult {
  const SearchVideo({
    required super.url,
    required super.title,
    required super.thumbnail,
    required this.uploader,
    required this.uploaderUrl,
    required this.duration,
    required this.views,
    required this.uploaded,
  });

  final String uploader;
  final String uploaderUrl;
  final int duration;
  final int views;
  final String uploaded;
}

final class SearchChannel extends SearchResult {
  const SearchChannel({
    required super.url,
    required super.title,
    required super.thumbnail,
    required this.subscribers,
    required this.description,
  });

  final int subscribers;
  final String description;
}

final class SearchPlaylist extends SearchResult {
  const SearchPlaylist({
    required super.url,
    required super.title,
    required super.thumbnail,
    required this.uploader,
    required this.videoCount,
  });

  final String uploader;
  final int videoCount;
}

class SearchPage {
  const SearchPage({
    required this.items,
    required this.nextPage,
  });

  final List<SearchResult> items;
  final Map<String, dynamic>? nextPage;

  bool get hasMore => nextPage != null;
}
