import '../../search/models/search_result.dart';
import '../models/channel_info.dart';

sealed class ChannelState {
  const ChannelState({
    this.info,
    this.videos = const [],
    this.nextPage,
  });

  final ChannelInfoData? info;
  final List<SearchVideo> videos;
  final Map<String, dynamic>? nextPage;

  bool get hasMore => nextPage != null;
}

final class ChannelInitial extends ChannelState {
  const ChannelInitial();
}

final class ChannelLoading extends ChannelState {
  const ChannelLoading();
}

final class ChannelLoaded extends ChannelState {
  const ChannelLoaded({
    required super.info,
    required super.videos,
    required super.nextPage,
  });
}

final class ChannelLoadingMore extends ChannelState {
  const ChannelLoadingMore({
    required super.info,
    required super.videos,
    required super.nextPage,
  });
}

final class ChannelError extends ChannelState {
  const ChannelError(
    this.message, {
    super.info,
    super.videos,
    super.nextPage,
  });

  final String message;
}
