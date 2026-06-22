import '../../../core/di/injection_container.dart';
import '../../../features/home/domain/usecases/get_top_headlines_usecase.dart';
import '../presentation/bloc/categories_bloc.dart';

void initCategories() {
  sl.registerFactory(
    () => CategoriesBloc(getTopHeadlines: sl<GetTopHeadlinesUseCase>()),
  );
}