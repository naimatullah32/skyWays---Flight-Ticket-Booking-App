import 'package:equatable/equatable.dart';
import '../../Models/user_model/user_model.dart';
import '../../Services/Splash/splash_service.dart';

class SplashState extends Equatable {
  final bool isChecking;
  final SplashDestination? destination;
  final UserModel? user;

  const SplashState({
    this.isChecking = true,
    this.destination,
    this.user,
  });

  SplashState copyWith({
    bool? isChecking,
    SplashDestination? destination,
    UserModel? user,
  }) {
    return SplashState(
      isChecking: isChecking ?? this.isChecking,
      destination: destination ?? this.destination,
      user: user ?? this.user,
    );
  }

  @override
  List<Object?> get props => [isChecking, destination, user];
}