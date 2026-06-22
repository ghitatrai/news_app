import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/storage/local_storage.dart';
import 'theme_event.dart';
import 'theme_state.dart';

class ThemeBloc extends Bloc<ThemeEvent, ThemeState> {
  final LocalStorage _localStorage;

  ThemeBloc({required LocalStorage localStorage})
      : _localStorage = localStorage,
        super(const ThemeState()) {
    on<ThemeLoaded>(_onLoaded);
    on<ThemeChanged>(_onChanged);
  }

  void _onLoaded(ThemeLoaded event, Emitter<ThemeState> emit) {
    final saved = _localStorage.getString(AppConstants.themeKey);
    final mode = switch (saved) {
      'dark'  => ThemeMode.dark,
      'light' => ThemeMode.light,
      _       => ThemeMode.system,
    };
    emit(state.copyWith(themeMode: mode));
  }

  Future<void> _onChanged(
    ThemeChanged event,
    Emitter<ThemeState> emit,
  ) async {
    final value = switch (event.themeMode) {
      ThemeMode.dark  => 'dark',
      ThemeMode.light => 'light',
      _               => 'system',
    };
    await _localStorage.setString(AppConstants.themeKey, value);
    emit(state.copyWith(themeMode: event.themeMode));
  }
}