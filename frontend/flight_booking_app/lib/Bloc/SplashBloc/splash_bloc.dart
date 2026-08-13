import 'package:flutter_bloc/flutter_bloc.dart';

import '../../Config/AppConstants/app_constants.dart';
import '../../Services/Splash/splash_service.dart';
import 'splash_event.dart';
import 'splash_state.dart';

class SplashBloc extends Bloc<SplashEvent, SplashState> {
  final SplashService _service;

  SplashBloc({required SplashService service})
      : _service = service,
        super(const SplashState()) {
    on<SplashStarted>(_onStarted);
  }

  Future<void> _onStarted(SplashStarted event, Emitter<SplashState> emit) async {
    // Animation aur API dono parallel — jo lamba lage utna wait
    final results = await Future.wait([
      _service.resolveDestination(),
      Future.delayed(AppConstants.splashDelay),
    ]);

    final result = results.first as SplashResult;

    emit(state.copyWith(
      isChecking: false,
      destination: result.destination,
      user: result.user,
    ));
  }
}