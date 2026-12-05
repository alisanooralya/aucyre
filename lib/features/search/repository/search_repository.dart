import 'package:flutter/services.dart';

import '../models/search_result.dart';

class SearchRepository {
  const SearchRepository([this._channel = const MethodChannel(channelName)]);

  static const String channelName = 'com.alisanooralya.aucyre/search';

  final MethodChannel _channel;

  Future<SearchPage> search({
    required String query,
    Map<String, dynamic>? nextPage,
  }) async {
    final response = await _channel.invokeMapMethod<String, dynamic>(
      'search',
      <String, dynamic>{
        'query': query,
        if (nextPage != null) 'nextPage': nextPage,
      },
    );

    if (response == null) {
      throw const FormatException('Empty response from native search');
    }

    final rawItems = response['items'] as List<dynamic>? ?? const [];
    final items = rawItems
        .map((item) => SearchResult.fromMap(Map<String, dynamic>.from(item as Map)))
        .toList(growable: false);

    final rawNextPage = response['nextPage'];
    return SearchPage(
      items: items,
      nextPage: rawNextPage == null
          ? null
          : Map<String, dynamic>.from(rawNextPage as Map),
    );
  }
}
