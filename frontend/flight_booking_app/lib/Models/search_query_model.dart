import 'dart:convert';

import 'package:equatable/equatable.dart';

import '../Utils/Enums/enums.dart';
import 'airport_model..dart';

class SearchQueryModel extends Equatable {
  final AirportModel from;
  final AirportModel to;
  final DateTime departureDate;
  final DateTime? returnDate;
  final int passengers;
  final CabinClass cabinClass;
  final TripType tripType;

  const SearchQueryModel({
    required this.from,
    required this.to,
    required this.departureDate,
    this.returnDate,
    this.passengers = 1,
    this.cabinClass = CabinClass.economy,
    this.tripType = TripType.oneWay,
  });

  bool get isValid =>
      !from.isEmpty && !to.isEmpty && from.code != to.code;

  Map<String, dynamic> toQueryParams() => {
    'from': from.code,
    'to': to.code,
    'date':
    '${departureDate.year}-${departureDate.month.toString().padLeft(2, '0')}-${departureDate.day.toString().padLeft(2, '0')}',
    'passengers': passengers,
    'cabinClass': cabinClass.apiValue,
  };

  Map<String, dynamic> toJson() => {
    'from': from.toJson(),
    'to': to.toJson(),
    'departureDate': departureDate.toIso8601String(),
    'returnDate': returnDate?.toIso8601String(),
    'passengers': passengers,
    'cabinClass': cabinClass.index,
    'tripType': tripType.index,
  };

  factory SearchQueryModel.fromJson(Map<String, dynamic> json) {
    return SearchQueryModel(
      from: AirportModel.fromJson(Map<String, dynamic>.from(json['from'])),
      to: AirportModel.fromJson(Map<String, dynamic>.from(json['to'])),
      departureDate:
      DateTime.tryParse(json['departureDate'] ?? '') ?? DateTime.now(),
      returnDate: json['returnDate'] == null
          ? null
          : DateTime.tryParse(json['returnDate']),
      passengers: (json['passengers'] as num?)?.toInt() ?? 1,
      cabinClass: CabinClass.values[(json['cabinClass'] as num?)?.toInt() ?? 0],
      tripType: TripType.values[(json['tripType'] as num?)?.toInt() ?? 0],
    );
  }

  String encode() => jsonEncode(toJson());
  static SearchQueryModel decode(String raw) =>
      SearchQueryModel.fromJson(jsonDecode(raw));

  SearchQueryModel copyWith({
    AirportModel? from,
    AirportModel? to,
    DateTime? departureDate,
    DateTime? returnDate,
    bool clearReturnDate = false,
    int? passengers,
    CabinClass? cabinClass,
    TripType? tripType,
  }) {
    return SearchQueryModel(
      from: from ?? this.from,
      to: to ?? this.to,
      departureDate: departureDate ?? this.departureDate,
      returnDate: clearReturnDate ? null : (returnDate ?? this.returnDate),
      passengers: passengers ?? this.passengers,
      cabinClass: cabinClass ?? this.cabinClass,
      tripType: tripType ?? this.tripType,
    );
  }

  @override
  List<Object?> get props =>
      [from, to, departureDate, returnDate, passengers, cabinClass, tripType];
}