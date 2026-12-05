import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../repository/stream_repository.dart';
import '../stream_selector.dart';
import 'player_event.dart';
import 'player_state.dart';

class PlayerBloc extends Bloc<PlayerEvent, PlayerState> {
  PlayerBloc(this._repository) : super(const PlayerInitial()) {
    on<PlayerStarted>(_onStarted);
  }

  final StreamRepository _repository;

  Future<void> _onStarted(PlayerStarted event, Emitter<PlayerState> emit) async {
    emit(const PlayerLoading());
    try {
      final info = await _repository.getStreamInfo(event.url);
      final choice = selectStreams(info);
      if (choice == null) {
        emit(const PlayerError('No playable stream found'));
        return;
      }
      emit(PlayerReady(info: info, choice: choice));
    } catch (error) {
      if (error is PlatformException) {
        emit(PlayerError(error.message ?? error.code));
      } else {
        emit(PlayerError(error.toString()));
      }
    }
  }
}
