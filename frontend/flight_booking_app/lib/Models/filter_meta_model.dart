import 'package:equatable/equatable.dart';

class AirlineOption extends Equatable {
  final String name;
  final String code;

  const AirlineOption({required this.name, required this.code});

  factory AirlineOption.fromJson(Map<String, dynamic> json) => AirlineOption(
    name: json['name']?.toString() ?? '',
    code: json['code']?.toString() ?? '',
  );

  @override
  List<Object?> get props => [code];
}

class FilterMetaModel extends Equatable {
  final double minPrice;
  final double maxPrice;
  final int minDuration;
  final int maxDuration;
  final List<AirlineOption> airlines;
  final int maxStops;
  final int total;

  const FilterMetaModel({
    this.minPrice = 0,
    this.maxPrice = 0,
    this.minDuration = 0,
    this.maxDuration = 0,
    this.airlines = const [],
    this.maxStops = 0,
    this.total = 0,
  });

  factory FilterMetaModel.fromJson(Map<String, dynamic> json) {
    return FilterMetaModel(
      minPrice: (json['minPrice'] as num?)?.toDouble() ?? 0,
      maxPrice: (json['maxPrice'] as num?)?.toDouble() ?? 0,
      minDuration: (json['minDuration'] as num?)?.toInt() ?? 0,
      maxDuration: (json['maxDuration'] as num?)?.toInt() ?? 0,
      airlines: (json['airlines'] as List?)
          ?.map((e) => AirlineOption.fromJson(Map<String, dynamic>.from(e)))
          .toList() ??
          const [],
      maxStops: (json['maxStops'] as num?)?.toInt() ?? 0,
      total: (json['total'] as num?)?.toInt() ?? 0,
    );
  }

  bool get isEmpty => total == 0;

  static const empty = FilterMetaModel();

  @override
  List<Object?> get props =>
      [minPrice, maxPrice, minDuration, maxDuration, airlines, maxStops, total];
}