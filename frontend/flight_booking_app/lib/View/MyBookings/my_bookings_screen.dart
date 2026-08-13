import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';


import '../../Bloc/MyBookingBloc/my_bookings_bloc..dart';
import '../../Bloc/MyBookingBloc/my_bookings_event.dart';
import '../../Bloc/MyBookingBloc/my_bookings_state.dart';
import '../../Config/AppColors/app_colors.dart';
import '../../Config/AppConstants/app_constants.dart';
import '../../Config/AppRoutes/routes_name.dart';
import '../../Config/Widgets/empty_state.dart';
import '../../Repository/Booking/booking_repository.dart';
import '../../Utils/Enums/enums.dart';
import '../../Utils/Extensions/context_extension.dart';
import '../../Utils/Helpers/service_locator.dart';
import '../Search/widgets/flight_card_shimmer.dart';
import 'Widgets/booking_card.dart';

class MyBookingsScreen extends StatelessWidget {
  const MyBookingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => MyBookingsBloc(repository: getIt<BookingRepository>())
        ..add(const MyBookingsRequested()),
      child: const _MyBookingsView(),
    );
  }
}

class _MyBookingsView extends StatelessWidget {
  const _MyBookingsView();

  static const _tabs = ['Upcoming', 'Completed', 'Cancelled'];

  void _confirmCancel(BuildContext context, String bookingId) {
    final bloc = context.read<MyBookingsBloc>();
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Cancel Booking?'),
        content: const Text(
          'This action cannot be undone. Your refund will be processed within 5-7 business days.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Keep Booking'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              bloc.add(MyBookingCancelRequested(bookingId));
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Cancel Booking'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Bookings')),
      body: BlocListener<MyBookingsBloc, MyBookingsState>(
        listenWhen: (p, c) => p.message != c.message && c.message.isNotEmpty,
        listener: (context, state) {
          context.showSnack(state.message, isError: !state.isSuccessMessage);
          context.read<MyBookingsBloc>().add(const MyBookingsMessageCleared());
        },
        child: Column(
          children: [
            // ---------- Tabs ----------
            BlocBuilder<MyBookingsBloc, MyBookingsState>(
              buildWhen: (p, c) => p.tabIndex != c.tabIndex,
              builder: (context, state) {
                return Container(
                  margin: const EdgeInsets.all(AppConstants.spaceMd),
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: context.isDark
                        ? AppColors.darkField
                        : AppColors.lightField,
                    borderRadius:
                    BorderRadius.circular(AppConstants.radiusMd),
                  ),
                  child: Row(
                    children: List.generate(_tabs.length, (i) {
                      final selected = state.tabIndex == i;
                      return Expanded(
                        child: GestureDetector(
                          onTap: () => context
                              .read<MyBookingsBloc>()
                              .add(MyBookingsTabChanged(i)),
                          child: AnimatedContainer(
                            duration: AppConstants.shortAnim,
                            padding:
                            const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color: selected
                                  ? AppColors.primary
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(
                                  AppConstants.radiusSm),
                            ),
                            child: Text(
                              _tabs[i],
                              textAlign: TextAlign.center,
                              style: context.text.bodyMedium?.copyWith(
                                color: selected
                                    ? Colors.white
                                    : context.subText,
                                fontWeight: selected
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                );
              },
            ),

            // ---------- List ----------
            Expanded(
              child: BlocBuilder<MyBookingsBloc, MyBookingsState>(
                builder: (context, state) {
                  if (state.isLoading) {
                    return ListView.builder(
                      padding: const EdgeInsets.symmetric(
                          horizontal: AppConstants.spaceMd),
                      itemCount: 3,
                      itemBuilder: (_, __) => const FlightCardShimmer(),
                    );
                  }

                  if (state.status == Status.failure) {
                    return EmptyState(
                      icon: Icons.cloud_off_rounded,
                      title: 'Something went wrong',
                      message: state.message,
                      actionLabel: 'Try Again',
                      onAction: () => context
                          .read<MyBookingsBloc>()
                          .add(const MyBookingsRequested()),
                    );
                  }

                  final bookings = state.currentTabBookings;

                  if (bookings.isEmpty) {
                    return EmptyState(
                      icon: Icons.luggage_rounded,
                      title: switch (state.tabIndex) {
                        0 => 'No upcoming trips',
                        1 => 'No completed trips',
                        _ => 'No cancelled bookings',
                      },
                      message: state.tabIndex == 0
                          ? 'Time to plan your next adventure!'
                          : 'Nothing to show here yet.',
                      actionLabel: state.tabIndex == 0 ? 'Search Flights' : null,
                      onAction: state.tabIndex == 0
                          ? () => Navigator.pushNamedAndRemoveUntil(
                          context, RoutesName.home, (_) => false)
                          : null,
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: () async {
                      context
                          .read<MyBookingsBloc>()
                          .add(const MyBookingsRequested());
                      await context
                          .read<MyBookingsBloc>()
                          .stream
                          .firstWhere((s) => s.status != Status.loading);
                    },
                    child: ListView.builder(
                      padding: const EdgeInsets.fromLTRB(
                        AppConstants.spaceMd,
                        0,
                        AppConstants.spaceMd,
                        AppConstants.spaceXl,
                      ),
                      itemCount: bookings.length,
                      itemBuilder: (_, index) {
                        final booking = bookings[index];
                        return BookingCard(
                          booking: booking,
                          isCancelling: state.cancellingId == booking.id,
                          onViewTicket: () => Navigator.pushNamed(
                            context,
                            RoutesName.bookingConfirmation,
                            arguments: booking,
                          ),
                          onCancel: booking.canCancel
                              ? () => _confirmCancel(context, booking.id)
                              : null,
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}