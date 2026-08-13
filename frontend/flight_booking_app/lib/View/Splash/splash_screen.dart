import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../Bloc/SplashBloc/splash_bloc.dart';
import '../../Bloc/SplashBloc/splash_event.dart';
import '../../Bloc/SplashBloc/splash_state.dart';
import '../../Config/AppColors/app_colors.dart';
import '../../Config/AppConstants/app_constants.dart';
import '../../Config/AppRoutes/routes_name.dart';
import '../../Services/Splash/splash_service.dart';
import '../../Utils/Helpers/service_locator.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SplashBloc(service: getIt<SplashService>())
        ..add(const SplashStarted()),
      child: const _SplashView(),
    );
  }
}

class _SplashView extends StatelessWidget {
  const _SplashView();

  void _navigate(BuildContext context, SplashDestination destination) {
    final route = switch (destination) {
      SplashDestination.onboarding => RoutesName.onboarding,
      SplashDestination.login => RoutesName.login,
      SplashDestination.home => RoutesName.home,
    };
    Navigator.pushNamedAndRemoveUntil(context, route, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<SplashBloc, SplashState>(
      listenWhen: (prev, curr) => curr.destination != null,
      listener: (context, state) => _navigate(context, state.destination!),
      child: Scaffold(
        body: Container(
          width: double.infinity,
          decoration: const BoxDecoration(gradient: AppColors.primaryGradient),
          child: const Stack(
            children: [
              _BackgroundCircles(),
              _SplashContent(),
            ],
          ),
        ),
      ),
    );
  }
}

/// Background pe halke se decorative circles — premium feel
class _BackgroundCircles extends StatelessWidget {
  const _BackgroundCircles();

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: Stack(
        children: [
          Positioned(
            top: -80,
            right: -60,
            child: _circle(220, Colors.white.withValues(alpha: 0.06)),
          ),
          Positioned(
            bottom: -100,
            left: -80,
            child: _circle(280, Colors.white.withValues(alpha: 0.04)),
          ),
          Positioned(
            top: 180,
            left: -40,
            child: _circle(120, AppColors.accent.withValues(alpha: 0.08)),
          ),
        ],
      ),
    );
  }

  Widget _circle(double size, Color color) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  );
}

/// Animation ke liye StatefulWidget — magar yahan koi APP STATE nahi hai.
/// Sirf AnimationController hai, jo Bloc ka kaam nahi.
class _SplashContent extends StatefulWidget {
  const _SplashContent();

  @override
  State<_SplashContent> createState() => _SplashContentState();
}

class _SplashContentState extends State<_SplashContent>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _logoScale;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );

    _logoScale = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.55, curve: Curves.elasticOut),
    );

    _fade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.4, 1.0, curve: Curves.easeIn),
    );

    _slide = Tween<Offset>(
      begin: const Offset(0, 0.4),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.4, 1.0, curve: Curves.easeOutCubic),
    ));

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Spacer(flex: 2),

          // ---- Logo ----
          ScaleTransition(
            scale: _logoScale,
            child: Container(
              width: 110,
              height: 110,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppConstants.radiusXl),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.25),
                    blurRadius: 30,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: const Icon(
                Icons.flight_takeoff_rounded,
                size: 56,
                color: AppColors.primary,
              ),
            ),
          ),

          const SizedBox(height: AppConstants.spaceLg),

          // ---- Name + tagline ----
          FadeTransition(
            opacity: _fade,
            child: SlideTransition(
              position: _slide,
              child: Column(
                children: [
                  Text(
                    AppConstants.appName,
                    style: text.displayLarge?.copyWith(
                      color: Colors.white,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: AppConstants.spaceXs),
                  Container(
                    width: 44,
                    height: 3,
                    decoration: BoxDecoration(
                      gradient: AppColors.accentGradient,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: AppConstants.spaceMd),
                  Text(
                    AppConstants.appTagline,
                    style: text.bodyMedium?.copyWith(
                      color: Colors.white.withValues(alpha: 0.75),
                      letterSpacing: 0.4,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const Spacer(flex: 2),

          // ---- Loader ----
          FadeTransition(
            opacity: _fade,
            child: const SizedBox(
              width: 26,
              height: 26,
              child: CircularProgressIndicator(
                strokeWidth: 2.2,
                valueColor: AlwaysStoppedAnimation(AppColors.accent),
              ),
            ),
          ),

          const SizedBox(height: AppConstants.spaceXl),
        ],
      ),
    );
  }
}