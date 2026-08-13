import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../Bloc/BookingBloc/booking_bloc.dart';
import '../../Bloc/BookingBloc/booking_event.dart';
import '../../Bloc/BookingBloc/booking_state.dart';
import '../../Config/AppColors/app_colors.dart';
import '../../Config/AppConstants/app_constants.dart';
import '../../Config/AppRoutes/routes_name.dart';
import '../../Config/Components/custom_button.dart';
import '../../Config/Widgets/shimmer_box.dart';
import '../../Models/flight_model.dart';
import '../../Repository/Booking/booking_repository.dart';
import '../../Utils/Enums/enums.dart';
import '../../Utils/Extensions/context_extension.dart';
import '../../Utils/Extensions/string_extension.dart';
import '../../Utils/Helpers/service_locator.dart';
import 'widgets/flight_timeline.dart';
import 'widgets/price_breakdown.dart';

class FlightDetailsScreen extends StatelessWidget {
  final FlightModel flight;
  final int passengerCount;

  const FlightDetailsScreen({
    super.key,
    required this.flight,
    this.passengerCount = 1,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => BookingBloc(repository: getIt<BookingRepository>())
        ..add(BookingFlightSelected(
          flight: flight,
          passengerCount: passengerCount,
        )),
      child: _DetailsView(flight: flight),
    );
  }
}

class _DetailsView extends StatelessWidget {
  final FlightModel flight;
  const _DetailsView({required this.flight});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Flight Details')),
      body: BlocListener<BookingBloc, BookingState>(
        listenWhen: (p, c) => c.status == Status.failure,
        listener: (context, state) =>
            context.showSnack(state.message, isError: true),
        child: ListView(
          padding: const EdgeInsets.all(AppConstants.spaceMd),
          children: [
            _AirlineHeader(flight: flight),
            const SizedBox(height: AppConstants.spaceMd),

            _Section(
              title: 'Itinerary',
              child: FlightTimeline(flight: flight),
            ),
            const SizedBox(height: AppConstants.spaceMd),

            _Section(
              title: 'Baggage Allowance',
              child: Column(
                children: [
                  _InfoRow(
                    icon: Icons.work_outline_rounded,
                    label: 'Cabin baggage',
                    value: flight.baggage.cabin,
                  ),
                  const SizedBox(height: AppConstants.spaceSm),
                  _InfoRow(
                    icon: Icons.luggage_rounded,
                    label: 'Check-in baggage',
                    value: flight.baggage.checkIn,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppConstants.spaceMd),

            _Section(
              title: 'Cancellation Policy',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        flight.refundable
                            ? Icons.check_circle_rounded
                            : Icons.cancel_rounded,
                        size: 18,
                        color: flight.refundable
                            ? AppColors.success
                            : AppColors.error,
                      ),
                      const SizedBox(width: AppConstants.spaceSm),
                      Text(
                        flight.refundable ? 'Refundable' : 'Non-refundable',
                        style: context.text.titleMedium?.copyWith(
                          color: flight.refundable
                              ? AppColors.success
                              : AppColors.error,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppConstants.spaceSm),
                  Text(
                    flight.cancellationPolicy.isEmpty
                        ? 'Cancellation allowed up to 24 hours before departure with applicable fees.'
                        : flight.cancellationPolicy,
                    style: context.text.bodyMedium?.copyWith(height: 1.5),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppConstants.spaceMd),

            // ---------- Price ----------
            BlocBuilder<BookingBloc, BookingState>(
              buildWhen: (p, c) => p.quote != c.quote || p.status != c.status,
              builder: (context, state) {
                return _Section(
                  title: 'Price Breakdown',
                  child: state.isLoading
                      ? const Column(
                    children: [
                      ShimmerBox(height: 18),
                      SizedBox(height: 10),
                      ShimmerBox(height: 18),
                      SizedBox(height: 10),
                      ShimmerBox(height: 26),
                    ],
                  )
                      : PriceBreakdown(quote: state.quote),
                );
              },
            ),

            const SizedBox(height: 100),
          ],
        ),
      ),
      bottomNavigationBar: const _BottomBar(),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BookingBloc, BookingState>(
      builder: (context, state) {
        final ready = state.status == Status.success && !state.quote.isEmpty;

        return Container(
          padding: EdgeInsets.fromLTRB(
            AppConstants.spaceMd,
            AppConstants.spaceMd,
            AppConstants.spaceMd,
            AppConstants.spaceMd + context.padding.bottom,
          ),
          decoration: BoxDecoration(
            color: context.cardColor,
            border: Border(top: BorderSide(color: context.borderColor)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Total price', style: context.text.bodySmall),
                    Text(
                      ready ? state.quote.totalPrice.toPrice : '—',
                      style: context.text.titleLarge
                          ?.copyWith(color: AppColors.accent, fontSize: 22),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppConstants.spaceMd),
              Expanded(
                flex: 2,
                child: GradientButton(
                  text: 'Continue Booking',
                  isLoading: state.isLoading,
                  onPressed: ready
                      ? () {
                    final bloc = context.read<BookingBloc>();
                    bloc.add(const BookingPassengerFormStarted());
                    Navigator.pushNamed(
                      context,
                      RoutesName.passengerDetails,
                      arguments: bloc,
                    );
                  }
                      : null,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ---------------- Small widgets ----------------

class _AirlineHeader extends StatelessWidget {
  final FlightModel flight;
  const _AirlineHeader({required this.flight});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.spaceMd),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(AppConstants.radiusLg),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(AppConstants.radiusSm),
            ),
            alignment: Alignment.center,
            child: Text(
              flight.airlineCode,
              style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 14),
            ),
          ),
          const SizedBox(width: AppConstants.spaceMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(flight.airline,
                    style: context.text.titleMedium
                        ?.copyWith(color: Colors.white),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
                Text(
                  '${flight.flightNumber} · ${flight.cabinLabel} · ${flight.stopsLabel}',
                  style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.75),
                      fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final Widget child;
  const _Section({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppConstants.spaceMd),
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(AppConstants.radiusLg),
        border: Border.all(color: context.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: context.text.titleMedium),
          const SizedBox(height: AppConstants.spaceMd),
          child,
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 19, color: context.subText),
        const SizedBox(width: AppConstants.spaceMd),
        Expanded(child: Text(label, style: context.text.bodyMedium)),
        Text(value, style: context.text.titleMedium?.copyWith(fontSize: 14)),
      ],
    );
  }
}