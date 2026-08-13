import 'package:flutter/material.dart';

import '../../../Config/AppColors/app_colors.dart';
import '../../../Config/AppConstants/app_constants.dart';
import '../../../Models/booking_model.dart';
import '../../../Utils/Enums/enums.dart';
import '../../../Utils/Extensions/context_extension.dart';
import '../../../Utils/Extensions/date_extension.dart';
import '../../../Utils/Extensions/string_extension.dart';

class BookingCard extends StatelessWidget {
  final BookingModel booking;
  final VoidCallback onViewTicket;
  final VoidCallback? onCancel;
  final bool isCancelling;

  const BookingCard({
    super.key,
    required this.booking,
    required this.onViewTicket,
    this.onCancel,
    this.isCancelling = false,
  });

  Color get _statusColor => switch (booking.status) {
    BookingStatus.confirmed => AppColors.success,
    BookingStatus.cancelled => AppColors.error,
    BookingStatus.completed => AppColors.info,
    BookingStatus.pending => AppColors.warning,
  };

  @override
  Widget build(BuildContext context) {
    final flight = booking.flight;

    return Container(
      margin: const EdgeInsets.only(bottom: AppConstants.spaceMd),
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(AppConstants.radiusLg),
        border: Border.all(color: context.borderColor),
      ),
      child: Column(
        children: [
          // ---------- Header ----------
          Padding(
            padding: const EdgeInsets.all(AppConstants.spaceMd),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(booking.bookingId,
                          style: context.text.titleMedium?.copyWith(
                              fontSize: 14, letterSpacing: 0.5)),
                      Text(
                        '${booking.passengers.length} ${booking.passengers.length == 1 ? 'passenger' : 'passengers'} · Booked ${booking.createdAt.timeAgo}',
                        style: context.text.bodySmall,
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: _statusColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    booking.status.label,
                    style: TextStyle(
                        color: _statusColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),

          Divider(height: 1, color: context.borderColor),

          // ---------- Flight ----------
          if (flight != null)
            Padding(
              padding: const EdgeInsets.all(AppConstants.spaceMd),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(flight.departure.code,
                                style: context.text.titleLarge
                                    ?.copyWith(fontSize: 22)),
                            Text(flight.departureTime.time,
                                style: context.text.bodyMedium),
                            Text(flight.departure.city,
                                style: context.text.bodySmall,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis),
                          ],
                        ),
                      ),
                      Column(
                        children: [
                          Text(flight.duration.toFlightDuration,
                              style: context.text.bodySmall),
                          const SizedBox(height: 3),
                          const Icon(Icons.flight_rounded,
                              size: 19, color: AppColors.accent),
                          const SizedBox(height: 3),
                          Text(flight.flightNumber,
                              style: context.text.bodySmall),
                        ],
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(flight.arrival.code,
                                style: context.text.titleLarge
                                    ?.copyWith(fontSize: 22)),
                            Text(flight.arrivalTime.time,
                                style: context.text.bodyMedium),
                            Text(flight.arrival.city,
                                style: context.text.bodySmall,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppConstants.spaceMd),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.calendar_today_rounded,
                              size: 14, color: context.subText),
                          const SizedBox(width: 6),
                          Text(flight.departureTime.shortDate,
                              style: context.text.bodyMedium),
                        ],
                      ),
                      Text(
                        booking.totalPrice.toPrice,
                        style: context.text.titleMedium
                            ?.copyWith(color: AppColors.accent),
                      ),
                    ],
                  ),
                ],
              ),
            ),

          Divider(height: 1, color: context.borderColor),

          // ---------- Actions ----------
          Padding(
            padding: const EdgeInsets.all(AppConstants.spaceSm),
            child: Row(
              children: [
                Expanded(
                  child: TextButton.icon(
                    onPressed: onViewTicket,
                    icon: const Icon(Icons.qr_code_rounded, size: 18),
                    label: const Text('View Ticket'),
                  ),
                ),
                if (onCancel != null || isCancelling) ...[
                  Container(
                      width: 1, height: 22, color: context.borderColor),
                  Expanded(
                    child: isCancelling
                        ? const Center(
                      child: SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                            strokeWidth: 2),
                      ),
                    )
                        : TextButton.icon(
                      onPressed: onCancel,
                      icon: const Icon(Icons.close_rounded, size: 18),
                      label: const Text('Cancel'),
                      style: TextButton.styleFrom(
                          foregroundColor: AppColors.error),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}