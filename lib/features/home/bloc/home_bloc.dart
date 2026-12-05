import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../repository/home_repository.dart';
import 'home_event.dart';
import 'home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  HomeBloc(this._repository) : super(const HomeInitial()) {
    on<HomeStarted>(_onStarted);
    on<HomeRefresh>(_onRefresh);
    on<HomeLoadMore>(_onLoadMore);
  }

  final HomeRepository _repository;

  Future<void> _onStarted(
    HomeStarted event,
    Emitter<HomeState> emit,
  ) async {
    final current = state;
    if (current is HomeLoaded ||
        current is HomeLoading ||
        current is HomeLoadingMore) {
      return;
    }

    emit(const HomeLoading());
    try {
      final page = await _repository.getTrending();
      emit(HomeLoaded(videos: page.videos, nextPage: page.nextPage));
    } catch (error) {
      emit(HomeError(_message(error)));
    }
  }

  Future<void> _onRefresh(
    HomeRefresh event,
    Emitter<HomeState> emit,
  ) async {
    final current = state;
    if (current is HomeLoading || current is HomeLoadingMore) return;

    emit(HomeLoading(
      videos: current.videos,
      nextPage: current.nextPage,
    ));

    try {
      final page = await _repository.getTrending();
      emit(HomeLoaded(videos: page.videos, nextPage: page.nextPage));
    } catch (error) {
      emit(HomeError(
        _message(error),
        videos: current.videos,
        nextPage: current.nextPage,
      ));
    }
  }

  Future<void> _onLoadMore(
    HomeLoadMore event,
    Emitter<HomeState> emit,
  ) async {
    final current = state;
    if (current is HomeLoading || current is HomeLoadingMore) return;
    if (current is! HomeLoaded && current is! HomeError) return;
    if (!current.hasMore) return;

    emit(HomeLoadingMore(
      videos: current.videos,
      nextPage: current.nextPage,
    ));

    try {
      final page = await _repository.getTrending(nextPage: current.nextPage);
      final known = current.videos.map((video) => video.url).toSet();
      final fresh = page.videos.where((video) => !known.contains(video.url));
      emit(HomeLoaded(
        videos: [...current.videos, ...fresh],
        nextPage: page.nextPage,
      ));
    } catch (error) {
      emit(HomeError(
        _message(error),
        videos: current.videos,
        nextPage: current.nextPage,
      ));
    }
  }

  String _message(Object error) {
    if (error is PlatformException) {
      return error.message ?? error.code;
    }
    return error.toString();
  }
}
