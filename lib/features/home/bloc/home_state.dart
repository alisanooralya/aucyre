import '../../search/models/search_result.dart';

sealed class HomeState {
  const HomeState({
    this.videos = const [],
    this.nextPage,
  });

  final List<SearchVideo> videos;
  final Map<String, dynamic>? nextPage;

  bool get hasMore => nextPage != null;
}

final class HomeInitial extends HomeState {
  const HomeInitial();
}

final class HomeLoading extends HomeState {
  const HomeLoading({
    super.videos,
    super.nextPage,
  });
}

final class HomeLoaded extends HomeState {
  const HomeLoaded({
    required super.videos,
    required super.nextPage,
  });
}

final class HomeLoadingMore extends HomeState {
  const HomeLoadingMore({
    required super.videos,
    required super.nextPage,
  });
}

final class HomeError extends HomeState {
  const HomeError(
    this.message, {
    super.videos,
    super.nextPage,
  });

  final String message;
}
