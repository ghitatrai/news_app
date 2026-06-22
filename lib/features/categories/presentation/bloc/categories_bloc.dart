import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../home/domain/usecases/get_top_headlines_usecase.dart';
import 'categories_event.dart';
import 'categories_state.dart';

class CategoriesBloc extends Bloc<CategoriesEvent, CategoriesState> {
  final GetTopHeadlinesUseCase _getTopHeadlines;

  // Reuses GetTopHeadlinesUseCase with a category param — no duplication!
  CategoriesBloc({required GetTopHeadlinesUseCase getTopHeadlines})
      : _getTopHeadlines = getTopHeadlines,
        super(const CategoriesState()) {
    on<CategoryNewsRequested>(_onRequested);
    on<CategoryNewsRefreshed>(_onRefreshed);
  }

  Future<void> _onRequested(
    CategoryNewsRequested event,
    Emitter<CategoriesState> emit,
  ) async {
    emit(state.copyWith(
      status: CategoriesStatus.loading,
      selectedCategory: event.category,
    ));

    final result = await _getTopHeadlines(category: event.category);

    if (result.failure != null && result.articles.isEmpty) {
      emit(state.copyWith(
        status: CategoriesStatus.failure,
        errorMessage: result.failure!.message,
      ));
    } else {
      emit(state.copyWith(
        status: CategoriesStatus.success,
        articles: result.articles,
      ));
    }
  }

  Future<void> _onRefreshed(
    CategoryNewsRefreshed event,
    Emitter<CategoriesState> emit,
  ) async {
    if (state.selectedCategory == null) return;
    add(CategoryNewsRequested(category: state.selectedCategory!));
  }
}