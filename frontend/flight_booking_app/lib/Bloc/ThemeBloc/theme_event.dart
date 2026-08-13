import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

abstract class ThemeEvent extends Equatable {
  const ThemeEvent();
  @override
  List<Object?> get props => [];
}

class ThemeToggled extends ThemeEvent {
  const ThemeToggled();
}

class ThemeChanged extends ThemeEvent {
  final ThemeMode mode;
  const ThemeChanged(this.mode);
  @override
  List<Object?> get props => [mode];
}
class ThemeLoaded extends ThemeEvent {
  const ThemeLoaded();
}