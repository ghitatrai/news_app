import '../../../core/di/injection_container.dart';
import '../../../core/storage/local_storage.dart';
import '../presentation/bloc/theme_bloc.dart';

void initSettings() {
  sl.registerLazySingleton(
    () => ThemeBloc(localStorage: sl<LocalStorage>()),
  );
}