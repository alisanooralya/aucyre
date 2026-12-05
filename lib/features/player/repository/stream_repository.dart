import 'package:flutter/services.dart';

import '../models/stream_info.dart';

class StreamRepository {
  const StreamRepository([this._channel = const MethodChannel(channelName)]);

  static const String channelName = 'com.alisanooralya.aucyre/search';

  final MethodChannel _channel;

  Future<StreamInfoData> getStreamInfo(String url) async {
    final response = await _channel.invokeMapMethod<String, dynamic>(
      'getStreamInfo',
      <String, dynamic>{'url': url},
    );

    if (response == null) {
      throw const FormatException('Empty response from native getStreamInfo');
    }
    return StreamInfoData.fromMap(response);
  }
}
