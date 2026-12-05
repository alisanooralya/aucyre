import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../repository/playlist_repository.dart';
import 'playlist_event.dart';
import 'playlist_state.dart';

class PlaylistBloc extends Bloc<PlaylistEvent, PlaylistState> {
  PlaylistBloc(this._repository) : super(const PlaylistInitial()) {
    on<PlaylistOpened>(_onOpened);
    on<PlaylistLoadMore>(_onLoadMore);
  }

  final PlaylistRepository _repository;
  String _url = '';

  Future<void> _onOpened(
    PlaylistOpened event,
    Emitter<PlaylistState> emit,
  ) async {
    _url = event.url;
    emit(const PlaylistLoading());
    try {
      final info = await _repository.getPlaylistInfo(_url);
      emit(PlaylistLoaded(
        info: info,
        videos: info.videos,
        nextPage: info.nextPage,
      ));
    } catch (error) {
      emit(PlaylistError(_message(error)));
    }
  }

  Future<void> _onLoadMore(
    PlaylistLoadMore event,
    Emitter<PlaylistState> emit,
  ) async {
    final current = state;
    if (current is PlaylistLoadingMore) return;
    if (current is! PlaylistLoaded && current is! PlaylistError) return;
    if (!current.hasMore || current.info == null) return;

    emit(PlaylistLoadingMore(
      info: current.info!,
      videos: current.videos,
      nextPage: current.nextPage,
    ));

    try {
      final page = await _repository.getPlaylistVideos(
        _url,
        nextPage: current.nextPage,
      );
      emit(PlaylistLoaded(
        info: current.info!,
        videos: [...current.videos, ...page.items],
        nextPage: page.nextPage,
      ));
    } catch (error) {
      emit(PlaylistError(
        _message(error),
        info: current.info,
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
