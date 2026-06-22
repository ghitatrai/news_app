import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:stream_transform/stream_transform.dart'; // 🌟 Required for reactive stream debouncing
import '../../domain/repositories/search_repository.dart';
import '../../domain/usecases/search_articles_usecase.dart';
import 'search_event.dart';
import 'search_state.dart';

// Custom event transformer for a clean 500ms debounce
EventTransformer<Event> debounceSequential<Event>(Duration duration) {
  return (events, mapper) => events.debounce(duration).switchMap(mapper);
}

class SearchBloc extends Bloc<SearchEvent, SearchState> {
  final SearchArticlesUseCase _searchArticles;
  final SearchRepository _repository;

  SearchBloc({
    required SearchArticlesUseCase searchArticles,
    required SearchRepository repository,
  })  : _searchArticles = searchArticles,
        _repository = repository,
        super(const SearchState()) {
    
    // 🌟 Clean initialization event handler
    on<LoadRecentSearches>(_onLoadRecentSearches);
    
    // 🌟 Apply the debounce transformer directly to the query changed stream
    on<SearchQueryChanged>(
      _onQueryChanged,
      transformer: debounceSequential(const Duration(milliseconds: 500)),
    );
    
    on<SearchSubmitted>(_onSubmitted);
    on<SearchCleared>(_onCleared);
    on<RecentSearchesCleared>(_onRecentCleared);
    on<RecentSearchTapped>(_onRecentTapped);
  }

  void _onLoadRecentSearches(
    LoadRecentSearches event,
    Emitter<SearchState> emit,
  ) {
    emit(state.copyWith(
      recentSearches: _repository.getRecentSearches(),
    ));
  }

  Future<void> _onQueryChanged(
    SearchQueryChanged event,
    Emitter<SearchState> emit,
  ) async {
    if (event.query.isEmpty) {
      emit(state.copyWith(
        status: SearchStatus.idle,
        query: '',
        results: [],
      ));
      return;
    }

    emit(state.copyWith(query: event.query));
    
    // Safely add the downstream submission event
    add(SearchSubmitted(query: event.query));
  }

  Future<void> _onSubmitted(
    SearchSubmitted event,
    Emitter<SearchState> emit,
  ) async {
    if (event.query.trim().isEmpty) return;

    emit(state.copyWith(
      status: SearchStatus.loading,
      query: event.query,
    ));

    final result = await _searchArticles(
      SearchParams(query: event.query),
    );

    if (result.failure != null && result.articles.isEmpty) {
      emit(state.copyWith(
        status: SearchStatus.failure,
        errorMessage: result.failure!.message,
      ));
      return;
    }

    emit(state.copyWith(
      status: result.articles.isEmpty
          ? SearchStatus.empty
          : SearchStatus.success,
      results: result.articles,
      recentSearches: _repository.getRecentSearches(),
    ));
  }

  void _onCleared(SearchCleared event, Emitter<SearchState> emit) {
    // 🌟 Cleaned up: No manual timer reference to cancel here
    emit(SearchState(recentSearches: _repository.getRecentSearches()));
  }

  Future<void> _onRecentCleared(
    RecentSearchesCleared event,
    Emitter<SearchState> emit,
  ) async {
    await _repository.clearRecentSearches();
    emit(state.copyWith(recentSearches: []));
  }

  void _onRecentTapped(
    RecentSearchTapped event,
    Emitter<SearchState> emit,
  ) {
    add(SearchSubmitted(query: event.query));
  }
  
  // 🌟 Cleaned up: No manual close() override with timer cancellations needed anymore!
}