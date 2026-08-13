import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../Config/AppColors/app_colors.dart';
import '../../../Config/AppConstants/app_constants.dart';
import '../../../Models/flight_model.dart';
import '../../../Utils/Extensions/context_extension.dart';
import '../../../Utils/Extensions/date_extension.dart';
import '../../../Utils/Extensions/string_extension.dart';

class FlightCard extends StatelessWidget {
  final FlightModel flight;
  final VoidCallback? onTap;
  final bool compact;

  const FlightCard({
    super.key,
    required this.flight,
    this.onTap,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: compact ? 280 : double.infinity,
        margin: EdgeInsets.only(
          right: compact ? AppConstants.spaceMd : 0,
          bottom: compact ? 0 : AppConstants.spaceMd,
        ),
        padding: const EdgeInsets.all(AppConstants.spaceMd),
        decoration: BoxDecoration(
          color: context.cardColor,
          borderRadius: BorderRadius.circular(AppConstants.radiusLg),
          border: Border.all(color: context.borderColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ---------- Airline ----------
            Row(
              children: [
                _AirlineLogo(flight: flight),
                const SizedBox(width: AppConstants.spaceSm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        flight.airline,
                        style: context.text.titleMedium?.copyWith(fontSize: 14),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        '${flight.flightNumber} · ${flight.cabinLabel}',
                        style: context.text.bodySmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                if (flight.isDirect)
                  _Badge(
                    text: 'Direct',
                    color: AppColors.success,
                  ),
              ],
            ),

            Divider(
                height: AppConstants.spaceLg, color: context.borderColor),

            // ---------- Timeline ----------
            Row(
              children: [
                _TimeBlock(
                  time: flight.departureTime.time,
                  code: flight.departure.code,
                  city: flight.departure.city,
                  alignment: CrossAxisAlignment.start,
                ),
                Expanded(
                  child: Column(
                    children: [
                      Text(flight.duration.toFlightDuration,
                          style: context.text.bodySmall),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          _dot(context),
                          Expanded(child: _line(context)),
                          Transform.rotate(
                            angle: 1.5708,
                            child: const Icon(Icons.flight_rounded,
                                size: 15, color: AppColors.accent),
                          ),
                          Expanded(child: _line(context)),
                          _dot(context),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(flight.stopsLabel,
                          style: context.text.bodySmall?.copyWith(
                            color: flight.isDirect
                                ? AppColors.success
                                : context.subText,
                          )),
                    ],
                  ),
                ),
                _TimeBlock(
                  time: flight.arrivalTime.time,
                  code: flight.arrival.code,
                  city: flight.arrival.city,
                  alignment: CrossAxisAlignment.end,
                ),
              ],
            ),

            Divider(
                height: AppConstants.spaceLg, color: context.borderColor),

            // ---------- Price ----------
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Price per person',
                        style: context.text.bodySmall),
                    Text(
                      flight.price.toPrice,
                      style: context.text.titleLarge?.copyWith(
                          color: AppColors.accent, fontSize: 21),
                    ),
                  ],
                ),
                if (flight.isAlmostFull)
                  _Badge(
                    text: '${flight.seatsAvailable} seats left',
                    color: AppColors.error,
                  )
                else
                  Row(
                    children: [
                      Text('View', style: context.text.labelLarge),
                      const Icon(Icons.chevron_right_rounded, size: 20),
                    ],
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _dot(BuildContext context) => Container(
    width: 6,
    height: 6,
    decoration: BoxDecoration(
        color: context.subText, shape: BoxShape.circle),
  );

  Widget _line(BuildContext context) => Container(
    height: 1,
    margin: const EdgeInsets.symmetric(horizontal: 3),
    color: context.borderColor,
  );
}

class _AirlineLogo extends StatelessWidget {
  final FlightModel flight;
  const _AirlineLogo({required this.flight});

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(AppConstants.radiusSm),
      ),
      alignment: Alignment.center,
      child: Text(
        flight.airlineCode,
        style: context.text.labelLarge
            ?.copyWith(fontSize: 12, color: AppColors.primary),
      ),
    );

    if (flight.airlineLogo.isEmpty) return fallback;

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppConstants.radiusSm),
      child: CachedNetworkImage(
        imageUrl: flight.airlineLogo,
        width: 38,
        height: 38,
        fit: BoxFit.contain,
        placeholder: (_, __) => fallback,
        errorWidget: (_, __, ___) => fallback,
      ),
    );
  }
}

class _TimeBlock extends StatelessWidget {
  final String time;
  final String code;
  final String city;
  final CrossAxisAlignment alignment;

  const _TimeBlock({
    required this.time,
    required this.code,
    required this.city,
    required this.alignment,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: alignment,
      children: [
        Text(time, style: context.text.titleLarge?.copyWith(fontSize: 18)),
        Text(code,
            style: context.text.bodyMedium
                ?.copyWith(fontWeight: FontWeight.w600)),
        SizedBox(
          width: 66,
          child: Text(
            city,
            style: context.text.bodySmall,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: alignment == CrossAxisAlignment.start
                ? TextAlign.start
                : TextAlign.end,
          ),
        ),
      ],
    );
  }
}

class _Badge extends StatelessWidget {
  final String text;
  final Color color;
  const _Badge({required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(
            color: color, fontSize: 11, fontWeight: FontWeight.w600),
      ),
    );
  }
}