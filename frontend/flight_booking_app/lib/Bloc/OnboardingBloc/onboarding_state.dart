import 'package:equatable/equatable.dart';
import '../../Models/onboarding_model.dart';

class OnboardingState extends Equatable {
  final int currentIndex;
  final bool isFinished;

  const OnboardingState({
    this.currentIndex = 0,
    this.isFinished = false,
  });

  int get totalPages => OnboardingModel.pages.length;
  bool get isLastPage => currentIndex == totalPages - 1;

  OnboardingState copyWith({int? currentIndex, bool? isFinished}) {
    return OnboardingState(
      currentIndex: currentIndex ?? this.currentIndex,
      isFinished: isFinished ?? this.isFinished,
    );
  }

  @override
  List<Object?> get props => [currentIndex, isFinished];
}