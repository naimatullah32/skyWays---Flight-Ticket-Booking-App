import 'package:flutter_bloc/flutter_bloc.dart';

/// Simple state — Cubit kaafi hai, poora Bloc zaroori nahi
class NavigationCubit extends Cubit<int> {
  NavigationCubit() : super(0);

  void changeTab(int index) => emit(index);
}