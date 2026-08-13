import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../Services/Storage/storage_service.dart';
import 'theme_event.dart';
import 'theme_state.dart';

class ThemeBloc extends Bloc<ThemeEvent, ThemeState> {
  final StorageService _storage;

  ThemeBloc({required StorageService storage})
      : _storage = storage,
        super(const ThemeState()) {
    on<ThemeLoaded>(_onLoaded);
    on<ThemeToggled>(_onToggled);
    on<ThemeChanged>(_onChanged);
  }

  void _onLoaded(ThemeLoaded event, Emitter<ThemeState> emit) {
    final mode = ThemeMode.values[_storage.themeModeIndex];
    emit(state.copyWith(themeMode: mode));
  }

  Future<void> _onToggled(ThemeToggled event, Emitter<ThemeState> emit) async {
    final next = state.isDark ? ThemeMode.light : ThemeMode.dark;
    await _storage.saveThemeMode(next.index);
    emit(state.copyWith(themeMode: next));
  }

  Future<void> _onChanged(ThemeChanged event, Emitter<ThemeState> emit) async {
    await _storage.saveThemeMode(event.mode.index);
    emit(state.copyWith(themeMode: event.mode));
  }
}