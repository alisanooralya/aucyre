import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../repository/channel_repository.dart';
import 'channel_event.dart';
import 'channel_state.dart';

class ChannelBloc extends Bloc<ChannelEvent, ChannelState> {
  ChannelBloc(this._repository) : super(const ChannelInitial()) {
    on<ChannelOpened>(_onOpened);
    on<ChannelLoadMore>(_onLoadMore);
  }

  final ChannelRepository _repository;
  String _url = '';

  Future<void> _onOpened(ChannelOpened event, Emitter<ChannelState> emit) async {
    _url = event.url;
    emit(const ChannelLoading());
    try {
      final info = await _repository.getChannelInfo(_url);
      final videos = await _repository.getChannelVideos(_url);
      emit(ChannelLoaded(
        info: info,
        videos: videos.items,
        nextPage: videos.nextPage,
      ));
    } catch (error) {
      emit(ChannelError(_message(error)));
    }
  }

  Future<void> _onLoadMore(
    ChannelLoadMore event,
    Emitter<ChannelState> emit,
  ) async {
    final current = state;
    if (current is! ChannelLoaded && current is! ChannelError) return;
    if (!current.hasMore || current.info == null) return;

    emit(ChannelLoadingMore(
      info: current.info!,
      videos: current.videos,
      nextPage: current.nextPage,
    ));

    try {
      final page = await _repository.getChannelVideos(
        _url,
        nextPage: current.nextPage,
      );
      emit(ChannelLoaded(
        info: current.info!,
        videos: [...current.videos, ...page.items],
        nextPage: page.nextPage,
      ));
    } catch (error) {
      emit(ChannelError(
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
