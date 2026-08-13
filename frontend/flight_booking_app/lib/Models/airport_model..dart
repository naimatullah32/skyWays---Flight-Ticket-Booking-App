import 'package:equatable/equatable.dart';

class AirportModel extends Equatable {
  final String code;
  final String city;
  final String country;
  final String airportName;
  final String terminal;

  const AirportModel({
    required this.code,
    required this.city,
    required this.country,
    required this.airportName,
    this.terminal = '',
  });

  factory AirportModel.fromJson(Map<String, dynamic> json) {
    return AirportModel(
      code: json['code']?.toString() ?? '',
      city: json['city']?.toString() ?? '',
      country: json['country']?.toString() ?? '',
      airportName: json['airportName']?.toString() ?? '',
      terminal: json['terminal']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'code': code,
    'city': city,
    'country': country,
    'airportName': airportName,
    'terminal': terminal,
  };

  static const empty =
  AirportModel(code: '', city: '', country: '', airportName: '');
  bool get isEmpty => code.isEmpty;

  /// Search me match karne ke liye
  bool matches(String query) {
    final q = query.toLowerCase();
    return code.toLowerCase().contains(q) ||
        city.toLowerCase().contains(q) ||
        country.toLowerCase().contains(q) ||
        airportName.toLowerCase().contains(q);
  }

  @override
  List<Object?> get props => [code, city, country, airportName, terminal];
}