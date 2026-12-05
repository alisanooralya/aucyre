import '../../search/models/search_result.dart';

int _asInt(dynamic value) => int.tryParse(value?.toString() ?? '') ?? -1;

String _asString(dynamic value) => value?.toString() ?? '';

String? _asNullableString(dynamic value) => value?.toString();

class ChannelInfoData {
  const ChannelInfoData({
    required this.name,
    required this.url,
    this.avatar,
    this.banner,
    this.subscribers,
    this.description,
    this.verified = false,
    this.tabs = const [],
  });

  final String name;
  final String url;
  final String? avatar;
  final String? banner;
  final int? subscribers;
  final String? description;
  final bool verified;
  final List<String> tabs;

  factory ChannelInfoData.fromMap(Map<String, dynamic> map) => ChannelInfoData(
        name: _asString(map['name']),
        url: _asString(map['url']),
        avatar: _asNullableString(map['avatar']),
        banner: _asNullableString(map['banner']),
        subscribers: int.tryParse(map['subscribers']?.toString() ?? ''),
        description: _asNullableString(map['description']),
        verified: map['verified'] == true,
        tabs: (map['tabs'] as List<dynamic>? ?? const [])
            .map((tab) => tab.toString())
            .toList(growable: false),
      );
}

class ChannelVideosPage {
  const ChannelVideosPage({
    required this.items,
    required this.nextPage,
  });

  final List<SearchVideo> items;
  final Map<String, dynamic>? nextPage;

  bool get hasMore => nextPage != null;

  factory ChannelVideosPage.fromMap(Map<String, dynamic> map) {
    final rawItems = map['items'] as List<dynamic>? ?? const [];
    final items = rawItems
        .map((item) => SearchResult.fromMap(Map<String, dynamic>.from(item as Map)))
        .whereType<SearchVideo>()
        .toList(growable: false);

    final rawNextPage = map['nextPage'];
    return ChannelVideosPage(
      items: items,
      nextPage: rawNextPage == null
          ? null
          : Map<String, dynamic>.from(rawNextPage as Map),
    );
  }
}
