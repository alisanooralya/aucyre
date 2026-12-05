import '../../search/models/search_result.dart';
import '../models/playlist_info.dart';

sealed class PlaylistState {
  const PlaylistState({
    this.info,
    this.videos = const [],
    this.nextPage,
  });

  final PlaylistInfoData? info;
  final List<SearchVideo> videos;
  final Map<String, dynamic>? nextPage;

  bool get hasMore => nextPage != null;
}

final class PlaylistInitial extends PlaylistState {
  const PlaylistInitial();
}

final class PlaylistLoading extends PlaylistState {
  const PlaylistLoading();
}

final class PlaylistLoaded extends PlaylistState {
  const PlaylistLoaded({
    required super.info,
    required super.videos,
    required super.nextPage,
  });
}

final class PlaylistLoadingMore extends PlaylistState {
  const PlaylistLoadingMore({
    required super.info,
    required super.videos,
    required super.nextPage,
  });
}

final class PlaylistError extends PlaylistState {
  const PlaylistError(
    this.message, {
    super.info,
    super.videos,
    super.nextPage,
  });

  final String message;
}
