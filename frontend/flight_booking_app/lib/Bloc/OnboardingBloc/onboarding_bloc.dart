import 'package:flutter_bloc/flutter_bloc.dart';

import '../../Services/Storage/storage_service.dart';
import 'onboarding_event.dart';
import 'onboarding_state.dart';

class OnboardingBloc extends Bloc<OnboardingEvent, OnboardingState> {
  final StorageService _storage;

  OnboardingBloc({required StorageService storage})
      : _storage = storage,
        super(const OnboardingState()) {
    on<OnboardingPageChanged>(_onPageChanged);
    on<OnboardingNextPressed>(_onNextPressed);
    on<OnboardingCompleted>(_onCompleted);
  }

  void _onPageChanged(OnboardingPageChanged event, Emitter<OnboardingState> emit) {
    emit(state.copyWith(currentIndex: event.index));
  }

  void _onNextPressed(OnboardingNextPressed event, Emitter<OnboardingState> emit) {
    if (state.isLastPage) {
      add(const OnboardingCompleted());
    } else {
      emit(state.copyWith(currentIndex: state.currentIndex + 1));
    }
  }

  Future<void> _onCompleted(
      OnboardingCompleted event, Emitter<OnboardingState> emit) async {
    await _storage.setOnboardingDone();
    emit(state.copyWith(isFinished: true));
  }
}