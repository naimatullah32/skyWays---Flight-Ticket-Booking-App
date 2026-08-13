import 'package:equatable/equatable.dart';

class DestinationModel extends Equatable {
  final String code;
  final String city;
  final String country;
  final String airportName;
  final double minPrice;
  final int flightCount;

  const DestinationModel({
    required this.code,
    required this.city,
    required this.country,
    required this.airportName,
    required this.minPrice,
    required this.flightCount,
  });

  factory DestinationModel.fromJson(Map<String, dynamic> json) {
    return DestinationModel(
      code: json['code']?.toString() ?? '',
      city: json['city']?.toString() ?? '',
      country: json['country']?.toString() ?? '',
      airportName: json['airportName']?.toString() ?? '',
      minPrice: (json['minPrice'] as num?)?.toDouble() ?? 0,
      flightCount: (json['flightCount'] as num?)?.toInt() ?? 0,
    );
  }

  @override
  List<Object?> get props => [code, city, minPrice];
}