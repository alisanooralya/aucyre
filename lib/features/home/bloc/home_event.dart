sealed class HomeEvent {
  const HomeEvent();
}

final class HomeStarted extends HomeEvent {
  const HomeStarted();
}

final class HomeRefresh extends HomeEvent {
  const HomeRefresh();
}

final class HomeLoadMore extends HomeEvent {
  const HomeLoadMore();
}
