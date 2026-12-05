import 'package:flutter/services.dart';

import '../models/channel_info.dart';

class ChannelRepository {
  const ChannelRepository([this._channel = const MethodChannel(channelName)]);

  static const String channelName = 'com.alisanooralya.aucyre/search';

  final MethodChannel _channel;

  Future<ChannelInfoData> getChannelInfo(String url) async {
    final response = await _channel.invokeMapMethod<String, dynamic>(
      'getChannelInfo',
      <String, dynamic>{'url': url},
    );
    if (response == null) {
      throw const FormatException('Empty response from getChannelInfo');
    }
    return ChannelInfoData.fromMap(response);
  }

  Future<ChannelVideosPage> getChannelVideos(
    String url, {
    Map<String, dynamic>? nextPage,
  }) async {
    final response = await _channel.invokeMapMethod<String, dynamic>(
      'getChannelVideos',
      <String, dynamic>{
        'url': url,
        'nextPage': ?nextPage,
      },
    );
    if (response == null) {
      throw const FormatException('Empty response from getChannelVideos');
    }
    return ChannelVideosPage.fromMap(response);
  }
}
