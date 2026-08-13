import 'package:equatable/equatable.dart';

import 'airport_model..dart';


class StopModel extends Equatable {
  final String code;
  final String city;
  final int layoverMinutes;

  const StopModel({
    required this.code,
    required this.city,
    required this.layoverMinutes,
  });

  factory StopModel.fromJson(Map<String, dynamic> json) => StopModel(
    code: json['code']?.toString() ?? '',
    city: json['city']?.toString() ?? '',
    layoverMinutes: (json['layoverMinutes'] as num?)?.toInt() ?? 0,
  );

  @override
  List<Object?> get props => [code, city, layoverMinutes];
}

class BaggageModel extends Equatable {
  final String cabin;
  final String checkIn;

  const BaggageModel({this.cabin = '7 kg', this.checkIn = '20 kg'});

  factory BaggageModel.fromJson(Map<String, dynamic>? json) => BaggageModel(
    cabin: json?['cabin']?.toString() ?? '7 kg',
    checkIn: json?['checkIn']?.toString() ?? '20 kg',
  );

  @override
  List<Object?> get props => [cabin, checkIn];
}

class FlightModel extends Equatable {
  final String id;
  final String airline;
  final String airlineCode;
  final String airlineLogo;
  final String flightNumber;

  final AirportModel departure;
  final AirportModel arrival;

  final DateTime departureTime;
  final DateTime arrivalTime;
  final int duration; // minutes

  final int stops;
  final List<StopModel> stopDetails;

  final double price;
  final String cabinClass;
  final int seatsAvailable;

  final BaggageModel baggage;
  final bool refundable;
  final String cancellationPolicy;
  final String aircraft;

  const FlightModel({
    required this.id,
    required this.airline,
    required this.airlineCode,
    required this.airlineLogo,
    required this.flightNumber,
    required this.departure,
    required this.arrival,
    required this.departureTime,
    required this.arrivalTime,
    required this.duration,
    required this.stops,
    required this.stopDetails,
    required this.price,
    required this.cabinClass,
    required this.seatsAvailable,
    required this.baggage,
    required this.refundable,
    required this.cancellationPolicy,
    required this.aircraft,
  });

  factory FlightModel.fromJson(Map<String, dynamic> json) {
    return FlightModel(
      id: json['_id']?.toString() ?? '',
      airline: json['airline']?.toString() ?? '',
      airlineCode: json['airlineCode']?.toString() ?? '',
      airlineLogo: json['airlineLogo']?.toString() ?? '',
      flightNumber: json['flightNumber']?.toString() ?? '',
      departure: AirportModel.fromJson(
          Map<String, dynamic>.from(json['departure'] ?? {})),
      arrival: AirportModel.fromJson(
          Map<String, dynamic>.from(json['arrival'] ?? {})),
      departureTime:
      DateTime.tryParse(json['departureTime']?.toString() ?? '')?.toLocal() ??
          DateTime.now(),
      arrivalTime:
      DateTime.tryParse(json['arrivalTime']?.toString() ?? '')?.toLocal() ??
          DateTime.now(),
      duration: (json['duration'] as num?)?.toInt() ?? 0,
      stops: (json['stops'] as num?)?.toInt() ?? 0,
      stopDetails: (json['stopDetails'] as List?)
          ?.map((e) => StopModel.fromJson(Map<String, dynamic>.from(e)))
          .toList() ??
          const [],
      price: (json['price'] as num?)?.toDouble() ?? 0,
      cabinClass: json['cabinClass']?.toString() ?? 'economy',
      seatsAvailable: (json['seatsAvailable'] as num?)?.toInt() ?? 0,
      baggage: BaggageModel.fromJson(
          json['baggage'] == null ? null : Map<String, dynamic>.from(json['baggage'])),
      refundable: json['refundable'] == true,
      cancellationPolicy: json['cancellationPolicy']?.toString() ?? '',
      aircraft: json['aircraft']?.toString() ?? '',
    );
  }

  bool get isDirect => stops == 0;

  String get stopsLabel => switch (stops) {
    0 => 'Direct',
    1 => '1 Stop',
    _ => '$stops Stops',
  };

  String get cabinLabel => switch (cabinClass) {
    'business' => 'Business',
    'first' => 'First Class',
    'premium_economy' => 'Premium Economy',
    _ => 'Economy',
  };

  bool get isAlmostFull => seatsAvailable > 0 && seatsAvailable <= 10;

  @override
  List<Object?> get props => [id, flightNumber, departureTime, price];
}