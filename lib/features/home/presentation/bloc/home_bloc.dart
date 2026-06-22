import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/get_breaking_news_usecase.dart';
import '../../domain/usecases/get_top_headlines_usecase.dart';
import 'home_event.dart';
import 'home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final GetBreakingNewsUseCase _getBreakingNews;
  final GetTopHeadlinesUseCase _getTopHeadlines;

  HomeBloc({
    required GetBreakingNewsUseCase getBreakingNews,
    required GetTopHeadlinesUseCase getTopHeadlines,
  })  : _getBreakingNews = getBreakingNews,
        _getTopHeadlines = getTopHeadlines,
        super(const HomeState()) {
    on<HomeStarted>(_onStarted);
    on<HomeRefreshed>(_onRefreshed);
    on<HomeLoadMoreHeadlines>(_onLoadMore);
  }

  Future<void> _onStarted(
    HomeStarted event,
    Emitter<HomeState> emit,
  ) async {
    emit(state.copyWith(status: HomeStatus.loading));
    await _fetchAll(emit, page: 1);
  }

  Future<void> _onRefreshed(
    HomeRefreshed event,
    Emitter<HomeState> emit,
  ) async {
    emit(state.copyWith(status: HomeStatus.refreshing));
    await _fetchAll(emit, page: 1);
  }

  Future<void> _onLoadMore(
    HomeLoadMoreHeadlines event,
    Emitter<HomeState> emit,
  ) async {
    if (state.hasReachedMax) return;

    final nextPage = state.currentPage + 1;
    final result = await _getTopHeadlines(page: nextPage);

    if (result.articles.isEmpty) {
      emit(state.copyWith(hasReachedMax: true));
      return;
    }

    emit(state.copyWith(
      topHeadlines: [...state.topHeadlines, ...result.articles],
      currentPage: nextPage,
    ));
  }

  Future<void> _fetchAll(Emitter<HomeState> emit, {required int page}) async {
    // Fetch both concurrently
    final results = await Future.wait([
      _getBreakingNews(page: page),
      _getTopHeadlines(page: page),
    ]);

    final breakingResult = results[0];
    final headlinesResult = results[1];

    // Determine if any failure was network-related (offline)
    final isOffline = breakingResult.failure?.runtimeType.toString()
            .contains('Network') ??
        false;

    final hasError = breakingResult.failure != null &&
        breakingResult.articles.isEmpty &&
        headlinesResult.articles.isEmpty;

    if (hasError) {
      emit(state.copyWith(
        status: HomeStatus.failure,
        errorMessage: breakingResult.failure?.message,
      ));
      return;
    }

    emit(state.copyWith(
      status: HomeStatus.success,
      breakingNews: breakingResult.articles,
      topHeadlines: headlinesResult.articles,
      isOffline: isOffline,
      currentPage: page,
      hasReachedMax: false,
      errorMessage: null,
    ));
  }
}