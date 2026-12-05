import 'package:flutter/services.dart';

import '../models/playlist_info.dart';

class PlaylistRepository {
  const PlaylistRepository([this._channel = const MethodChannel(channelName)]);

  static const String channelName = 'com.alisanooralya.aucyre/search';

  final MethodChannel _channel;

  Future<PlaylistInfoData> getPlaylistInfo(String url) async {
    final response = await _channel.invokeMapMethod<String, dynamic>(
      'getPlaylistInfo',
      <String, dynamic>{'url': url},
    );
    if (response == null) {
      throw const FormatException('Empty response from getPlaylistInfo');
    }
    return PlaylistInfoData.fromMap(response);
  }

  Future<PlaylistVideosPage> getPlaylistVideos(
    String url, {
    Map<String, dynamic>? nextPage,
  }) async {
    final response = await _channel.invokeMapMethod<String, dynamic>(
      'getPlaylistVideos',
      <String, dynamic>{
        'url': url,
        'nextPage': ?nextPage,
      },
    );
    if (response == null) {
      throw const FormatException('Empty response from getPlaylistVideos');
    }
    return PlaylistVideosPage.fromMap(response);
  }
}
