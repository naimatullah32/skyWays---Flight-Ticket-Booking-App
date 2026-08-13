import 'package:flutter/material.dart';

import '../../Models/search_query_model.dart';
import '../../View/Authentication/forgot_password_screen.dart';
import '../../View/Authentication/login_screen.dart';
import '../../View/Authentication/register_screen.dart';
import '../../View/Home/Main_screen.dart';
import '../../View/Home/home_screen.dart';
import '../../View/MyBookings/my_bookings_screen.dart';
import '../../View/Notifications/notifications_screen.dart';
import '../../View/Onboarding/onboarding_screen.dart';
import '../../View/Profile/profileScreen.dart';
import '../../View/Search/search_screen.dart';
import '../../View/Splash/splash_screen.dart';
import 'routes_name.dart';
import '../../Bloc/BookingBloc/booking_bloc.dart';
import '../../Models/booking_model.dart';
import '../../Models/flight_model.dart';
import '../../View/BookingConfirmation/booking_confirmation_screen.dart';
import '../../View/FlightDetails/flight_details_screen.dart';
import '../../View/PassengerDetails/passenger_details_screen.dart';

class AppRoutes {
  AppRoutes._();

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case RoutesName.splash:
        return _page(const SplashScreen(), settings);

      case RoutesName.onboarding:
        return _page(const OnboardingScreen(), settings);

      case RoutesName.login:
        return _page(const LoginScreen(), settings);

      case RoutesName.register:
        return _page(const RegisterScreen(), settings);

      case RoutesName.forgotPassword:
        return _page(const ForgotPasswordScreen(), settings);

      // case RoutesName.home:
      //   return _page(const HomeScreen(), settings);

      case RoutesName.search:
        final query = settings.arguments as SearchQueryModel;
        return _page(SearchScreen(query: query), settings);

      case RoutesName.flightDetails:
        final args = settings.arguments;
        // Home se sirf flight aata hai, Search se map
        if (args is FlightModel) {
          return _page(FlightDetailsScreen(flight: args), settings);
        }
        final map = args as Map<String, dynamic>;
        return _page(
          FlightDetailsScreen(
            flight: map['flight'] as FlightModel,
            passengerCount: (map['query'] as dynamic)?.passengers ?? 1,
          ),
          settings,
        );

      case RoutesName.passengerDetails:
        return _page(
          PassengerDetailsScreen(bloc: settings.arguments as BookingBloc),
          settings,
        );

      case RoutesName.bookingConfirmation:
        return _page(
          BookingConfirmationScreen(
              booking: settings.arguments as BookingModel),
          settings,
        );


      case RoutesName.home:
        return _page(const MainScreen(), settings);      // 👈 MainScreen

      case RoutesName.myBookings:
        return _page(const MyBookingsScreen(), settings);

      case RoutesName.notifications:
        return _page(const NotificationsScreen(), settings);

      case RoutesName.profile:
        return _page(const ProfileScreen(), settings);

      default:
        return _page(_UndefinedRoute(name: settings.name), settings);
    }
  }

  static PageRouteBuilder _page(Widget child, RouteSettings settings) {
    return PageRouteBuilder(
      settings: settings,
      transitionDuration: const Duration(milliseconds: 350),
      pageBuilder: (_, __, ___) => child,
      transitionsBuilder: (_, animation, __, page) {
        final curved =
        CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.03),
              end: Offset.zero,
            ).animate(curved),
            child: page,
          ),
        );
      },
    );
  }
}

/// Temporary — Step 5 me hat jayega
class _ComingSoon extends StatelessWidget {
  const _ComingSoon();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: Text('Login Screen — Coming in Step 5 ✅')),
    );
  }
}

class _UndefinedRoute extends StatelessWidget {
  final String? name;
  const _UndefinedRoute({this.name});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(child: Text('No route defined for "$name"')),
    );
  }
}