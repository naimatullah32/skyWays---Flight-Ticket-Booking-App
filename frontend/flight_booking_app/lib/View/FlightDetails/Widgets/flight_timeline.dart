import 'package:flutter/material.dart';

import '../../../Config/AppColors/app_colors.dart';
import '../../../Config/AppConstants/app_constants.dart';
import '../../../Models/flight_model.dart';
import '../../../Utils/Extensions/context_extension.dart';
import '../../../Utils/Extensions/date_extension.dart';

class FlightTimeline extends StatelessWidget {
  final FlightModel flight;
  const FlightTimeline({super.key, required this.flight});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _Point(
          time: flight.departureTime.time,
          date: flight.departureTime.dayMonth,
          code: flight.departure.code,
          city: flight.departure.city,
          airport: flight.departure.airportName,
          terminal: flight.departure.terminal,
          isFirst: true,
        ),
        _Connector(
          duration: flight.duration.toFlightDuration,
          stops: flight.stopDetails,
          aircraft: flight.aircraft,
        ),
        _Point(
          time: flight.arrivalTime.time,
          date: flight.arrivalTime.dayMonth,
          code: flight.arrival.code,
          city: flight.arrival.city,
          airport: flight.arrival.airportName,
          terminal: flight.arrival.terminal,
          isFirst: false,
        ),
      ],
    );
  }
}

class _Point extends StatelessWidget {
  final String time, date, code, city, airport, terminal;
  final bool isFirst;

  const _Point({
    required this.time,
    required this.date,
    required this.code,
    required this.city,
    required this.airport,
    required this.terminal,
    required this.isFirst,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 62,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(time, style: context.text.titleLarge?.copyWith(fontSize: 18)),
              Text(date, style: context.text.bodySmall),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 6, right: AppConstants.spaceMd),
          child: Container(
            width: 13,
            height: 13,
            decoration: BoxDecoration(
              color: isFirst ? AppColors.accent : AppColors.primary,
              shape: BoxShape.circle,
              border: Border.all(color: context.cardColor, width: 2.5),
            ),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('$city ($code)', style: context.text.titleMedium),
              Text(airport, style: context.text.bodySmall),
              if (terminal.isNotEmpty)
                Text('Terminal $terminal',
                    style: context.text.bodySmall
                        ?.copyWith(color: AppColors.accent)),
            ],
          ),
        ),
      ],
    );
  }
}

class _Connector extends StatelessWidget {
  final String duration;
  final List<StopModel> stops;
  final String aircraft;

  const _Connector({
    required this.duration,
    required this.stops,
    required this.aircraft,
  });

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(width: 62),
          Padding(
            padding: const EdgeInsets.only(left: 6, right: 6 + AppConstants.spaceMd),
            child: Container(width: 2, color: context.borderColor),
          ),
          Expanded(
            child: Padding(
              padding:
              const EdgeInsets.symmetric(vertical: AppConstants.spaceMd),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.schedule_rounded,
                          size: 15, color: context.subText),
                      const SizedBox(width: 6),
                      Text(duration, style: context.text.bodyMedium),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(Icons.airlines_rounded,
                          size: 15, color: context.subText),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(aircraft,
                            style: context.text.bodySmall,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis),
                      ),
                    ],
                  ),
                  ...stops.map((s) => Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Row(
                      children: [
                        const Icon(Icons.pause_circle_outline_rounded,
                            size: 15, color: AppColors.warning),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'Layover in ${s.city} · ${s.layoverMinutes.toFlightDuration}',
                            style: context.text.bodySmall
                                ?.copyWith(color: AppColors.warning),
                          ),
                        ),
                      ],
                    ),
                  )),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}