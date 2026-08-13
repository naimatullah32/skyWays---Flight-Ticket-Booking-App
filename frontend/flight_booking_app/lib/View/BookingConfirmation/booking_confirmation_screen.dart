import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../Config/AppColors/app_colors.dart';
import '../../Config/AppConstants/app_constants.dart';
import '../../Config/AppRoutes/routes_name.dart';
import '../../Config/Components/custom_button.dart';
import '../../Models/booking_model.dart';
import '../../Utils/Extensions/context_extension.dart';
import '../../Utils/Extensions/date_extension.dart';
import '../../Utils/Extensions/string_extension.dart';

class BookingConfirmationScreen extends StatelessWidget {
  final BookingModel booking;

  const BookingConfirmationScreen({super.key, required this.booking});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          Navigator.pushNamedAndRemoveUntil(
              context, RoutesName.home, (_) => false);
        }
      },
      child: Scaffold(
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(AppConstants.spaceMd),
            children: [
              const _SuccessAnimation(),
              const SizedBox(height: AppConstants.spaceLg),

              Text('Booking Confirmed!',
                  textAlign: TextAlign.center,
                  style: context.text.displayLarge?.copyWith(fontSize: 26)),
              const SizedBox(height: AppConstants.spaceSm),
              Text(
                'Your e-ticket has been sent to your email.',
                textAlign: TextAlign.center,
                style: context.text.bodyMedium,
              ),

              const SizedBox(height: AppConstants.spaceLg),
              _TicketCard(booking: booking),
              const SizedBox(height: AppConstants.spaceLg),

              CustomButton(
                text: 'View My Bookings',
                icon: Icons.receipt_long_rounded,
                onPressed: () => Navigator.pushNamedAndRemoveUntil(
                  context,
                  RoutesName.myBookings,
                      (route) => route.settings.name == RoutesName.home,
                ),
              ),
              const SizedBox(height: AppConstants.spaceSm),
              CustomButton(
                text: 'Back to Home',
                isOutlined: true,
                onPressed: () => Navigator.pushNamedAndRemoveUntil(
                    context, RoutesName.home, (_) => false),
              ),
              const SizedBox(height: AppConstants.spaceLg),
            ],
          ),
        ),
      ),
    );
  }
}

class _SuccessAnimation extends StatefulWidget {
  const _SuccessAnimation();

  @override
  State<_SuccessAnimation> createState() => _SuccessAnimationState();
}

class _SuccessAnimationState extends State<_SuccessAnimation>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ScaleTransition(
        scale: CurvedAnimation(parent: _controller, curve: Curves.elasticOut),
        child: Container(
          width: 96,
          height: 96,
          decoration: BoxDecoration(
            color: AppColors.success.withValues(alpha: 0.13),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.check_circle_rounded,
              size: 60, color: AppColors.success),
        ),
      ),
    );
  }
}

class _TicketCard extends StatelessWidget {
  final BookingModel booking;
  const _TicketCard({required this.booking});

  @override
  Widget build(BuildContext context) {
    final flight = booking.flight;

    return Container(
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(AppConstants.radiusLg),
        border: Border.all(color: context.borderColor),
      ),
      child: Column(
        children: [
          // ---------- Header ----------
          Container(
            padding: const EdgeInsets.all(AppConstants.spaceMd),
            decoration: const BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.vertical(
                  top: Radius.circular(AppConstants.radiusLg)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Booking ID',
                        style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.7),
                            fontSize: 11)),
                    Text(booking.bookingId,
                        style: context.text.titleLarge
                            ?.copyWith(color: Colors.white, fontSize: 19)),
                  ],
                ),
                IconButton(
                  onPressed: () {
                    Clipboard.setData(
                        ClipboardData(text: booking.bookingId));
                    context.showSnack('Booking ID copied');
                  },
                  icon: const Icon(Icons.copy_rounded,
                      color: Colors.white, size: 20),
                ),
              ],
            ),
          ),

          // ---------- Flight ----------
          if (flight != null)
            Padding(
              padding: const EdgeInsets.all(AppConstants.spaceMd),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(flight.departure.code,
                              style: context.text.displayLarge
                                  ?.copyWith(fontSize: 27)),
                          Text(flight.departure.city,
                              style: context.text.bodySmall),
                          Text(flight.departureTime.time,
                              style: context.text.titleMedium),
                        ],
                      ),
                      Column(
                        children: [
                          Icon(Icons.flight_rounded,
                              color: AppColors.accent, size: 22),
                          const SizedBox(height: 3),
                          Text(flight.duration.toFlightDuration,
                              style: context.text.bodySmall),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(flight.arrival.code,
                              style: context.text.displayLarge
                                  ?.copyWith(fontSize: 27)),
                          Text(flight.arrival.city,
                              style: context.text.bodySmall),
                          Text(flight.arrivalTime.time,
                              style: context.text.titleMedium),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: AppConstants.spaceMd),
                  Container(
                    padding: const EdgeInsets.all(AppConstants.spaceSm),
                    decoration: BoxDecoration(
                      color: context.isDark
                          ? AppColors.darkField
                          : AppColors.lightField,
                      borderRadius:
                      BorderRadius.circular(AppConstants.radiusSm),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _MiniInfo(
                            label: 'Flight', value: flight.flightNumber),
                        _MiniInfo(
                            label: 'Date',
                            value: flight.departureTime.dayMonth),
                        _MiniInfo(
                            label: 'Class', value: flight.cabinLabel),
                      ],
                    ),
                  ),
                ],
              ),
            ),

          // ---------- Perforation ----------
          _Perforation(),

          // ---------- Passengers ----------
          Padding(
            padding: const EdgeInsets.all(AppConstants.spaceMd),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Passengers', style: context.text.titleMedium),
                const SizedBox(height: AppConstants.spaceSm),
                ...booking.passengers.map((p) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    children: [
                      const Icon(Icons.person_rounded,
                          size: 16, color: AppColors.accent),
                      const SizedBox(width: AppConstants.spaceSm),
                      Expanded(
                        child: Text(p.fullName,
                            style: context.text.bodyLarge,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis),
                      ),
                      Text(p.passportNumber,
                          style: context.text.bodySmall),
                    ],
                  ),
                )),
                Divider(
                    height: AppConstants.spaceLg,
                    color: context.borderColor),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Total Paid', style: context.text.titleMedium),
                    Text(
                      booking.totalPrice.toPrice,
                      style: context.text.titleLarge
                          ?.copyWith(color: AppColors.accent, fontSize: 20),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // ---------- QR ----------
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppConstants.spaceLg),
            decoration: BoxDecoration(
              color: context.isDark
                  ? AppColors.darkField
                  : AppColors.lightField,
              borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(AppConstants.radiusLg)),
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(AppConstants.spaceSm),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius:
                    BorderRadius.circular(AppConstants.radiusSm),
                  ),
                  child: QrImageView(
                    data: booking.ticketData,
                    size: 128,
                    backgroundColor: Colors.white,
                  ),
                ),
                const SizedBox(height: AppConstants.spaceSm),
                Text('Show this code at check-in',
                    style: context.text.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniInfo extends StatelessWidget {
  final String label;
  final String value;
  const _MiniInfo({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label, style: context.text.bodySmall),
        Text(value,
            style: context.text.titleMedium?.copyWith(fontSize: 13)),
      ],
    );
  }
}

class _Perforation extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _notch(context, isLeft: true),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final count = (constraints.maxWidth / 10).floor();
              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(
                  count,
                      (_) => Container(
                    width: 5,
                    height: 1.5,
                    color: context.borderColor,
                  ),
                ),
              );
            },
          ),
        ),
        _notch(context, isLeft: false),
      ],
    );
  }

  Widget _notch(BuildContext context, {required bool isLeft}) {
    return Container(
      width: 18,
      height: 18,
      decoration: BoxDecoration(
        color: context.theme.scaffoldBackgroundColor,
        borderRadius: BorderRadius.horizontal(
          left: isLeft ? Radius.zero : const Radius.circular(9),
          right: isLeft ? const Radius.circular(9) : Radius.zero,
        ),
      ),
    );
  }
}