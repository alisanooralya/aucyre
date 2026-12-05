import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../repository/search_repository.dart';
import 'search_event.dart';
import 'search_state.dart';

class SearchBloc extends Bloc<SearchEvent, SearchState> {
  SearchBloc(this._repository) : super(const SearchInitial()) {
    on<SearchQueryChanged>(_onQueryChanged);
    on<SearchLoadMore>(_onLoadMore);
  }

  final SearchRepository _repository;
  String _query = '';

  Future<void> _onQueryChanged(
    SearchQueryChanged event,
    Emitter<SearchState> emit,
  ) async {
    final query = event.query.trim();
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

  String _message(Object error) {
    if (error is PlatformException) {
      return error.message ?? error.code;
    }
    return error.toString();
  }
}
