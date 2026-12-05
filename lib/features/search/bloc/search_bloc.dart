import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/daos/search_history_dao.dart';
import '../../../data/database.dart';
import '../repository/search_repository.dart';
import 'search_event.dart';
import 'search_state.dart';

class SearchBloc extends Bloc<SearchEvent, SearchState> {
  SearchBloc(this._repository, this._history) : super(const SearchInitial()) {
    on<SearchQueryChanged>(_onQueryChanged);
    on<SearchSubmitted>(_onSubmitted);
    on<SearchLoadMore>(_onLoadMore);
    on<SearchHistoryDeleted>(_onHistoryDeleted);
    on<SearchHistoryCleared>(_onHistoryCleared);
  }

  final SearchRepository _repository;
  final SearchHistoryDao _history;

  String _query = '';

  Stream<List<SearchHistoryData>> get history => _history.watchRecent();

  Future<void> _onQueryChanged(
    SearchQueryChanged event,
    Emitter<SearchState> emit,
  ) {
    return _search(event.query, emit);
  }

  Future<void> _onSubmitted(
    SearchSubmitted event,
    Emitter<SearchState> emit,
  ) async {
    final query = event.query.trim();
    if (query.isEmpty) return;

    try {
      await _history.record(query);
    } catch (_) {
      // A history write must never block the search itself.
    }
    await _search(query, emit);
  }

  Future<void> _search(String rawQuery, Emitter<SearchState> emit) async {
    final query = rawQuery.trim();
    if (query.isEmpty) {
      _query = '';
      emit(const SearchInitial());
      return;
    }

    _query = query;
    emit(const SearchLoading());

    try {
      final page = await _repository.search(query: query);
      emit(SearchLoaded(items: page.items, nextPage: page.nextPage));
    } catch (error) {
      emit(SearchError(_message(error)));
    }
  }

  Future<void> _onLoadMore(
    SearchLoadMore event,
    Emitter<SearchState> emit,
  ) async {
    final current = state;
    if (current is! SearchLoaded && current is! SearchError) return;
    if (!current.hasMore) return;

    emit(SearchLoadingMore(items: current.items, nextPage: current.nextPage));

    try {
      final page = await _repository.search(
        query: _query,
        nextPage: current.nextPage,
      );
      emit(SearchLoaded(
        items: [...current.items, ...page.items],
        nextPage: page.nextPage,
      ));
    } catch (error) {
      emit(SearchError(
        _message(error),
        items: current.items,
        nextPage: current.nextPage,
      ));
    }
  }

  Future<void> _onHistoryDeleted(
    SearchHistoryDeleted event,
    Emitter<SearchState> emit,
  ) async {
    await _history.deleteOne(event.keyword);
  }

  Future<void> _onHistoryCleared(
    SearchHistoryCleared event,
    Emitter<SearchState> emit,
  ) async {
    await _history.deleteAll();
  }

  String _message(Object error) {
    if (error is PlatformException) {
      return error.message ?? error.code;
    }
    return error.toString();
  }
}
