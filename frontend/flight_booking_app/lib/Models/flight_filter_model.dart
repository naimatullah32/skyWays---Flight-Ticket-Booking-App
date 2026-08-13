import 'package:equatable/equatable.dart';

import '../Utils/Enums/enums.dart';

class FlightFilterModel extends Equatable {
  final double? minPrice;
  final double? maxPrice;
  final Set<String> airlineCodes;
  final int? stops; // null = any, 0 = direct only
  final int? maxDuration;
  final DepartureSlot? departureSlot;
  final SortOption sortBy;

  const FlightFilterModel({
    this.minPrice,
    this.maxPrice,
    this.airlineCodes = const {},
    this.stops,
    this.maxDuration,
    this.departureSlot,
    this.sortBy = SortOption.priceLowToHigh,
  });

  /// Kitne filters lage hain (badge dikhane ke liye)
  int get activeCount {
    var count = 0;
    if (minPrice != null || maxPrice != null) count++;
    if (airlineCodes.isNotEmpty) count++;
    if (stops != null) count++;
    if (maxDuration != null) count++;
    if (departureSlot != null) count++;
    return count;
  }

  bool get hasFilters => activeCount > 0;

  Map<String, dynamic> toQueryParams() {
    final params = <String, dynamic>{
      'sortBy': switch (sortBy) {
        SortOption.priceLowToHigh => 'price_asc',
        SortOption.priceHighToLow => 'price_desc',
        SortOption.durationShortest => 'duration_asc',
        SortOption.departureEarliest => 'departure_asc',
      },
    };

    if (minPrice != null) params['minPrice'] = minPrice!.round();
    if (maxPrice != null) params['maxPrice'] = maxPrice!.round();
    if (airlineCodes.isNotEmpty) params['airlines'] = airlineCodes.join(',');
    if (stops != null) params['stops'] = stops;
    if (maxDuration != null) params['maxDuration'] = maxDuration;
    if (departureSlot != null) params['departureSlot'] = departureSlot!.apiValue;

    return params;
  }

  FlightFilterModel copyWith({
    double? minPrice,
    double? maxPrice,
    Set<String>? airlineCodes,
    int? stops,
    int? maxDuration,
    DepartureSlot? departureSlot,
    SortOption? sortBy,
    bool clearPrice = false,
    bool clearStops = false,
    bool clearDuration = false,
    bool clearSlot = false,
  }) {
    return FlightFilterModel(
      minPrice: clearPrice ? null : (minPrice ?? this.minPrice),
      maxPrice: clearPrice ? null : (maxPrice ?? this.maxPrice),
      airlineCodes: airlineCodes ?? this.airlineCodes,
      stops: clearStops ? null : (stops ?? this.stops),
      maxDuration: clearDuration ? null : (maxDuration ?? this.maxDuration),
      departureSlot: clearSlot ? null : (departureSlot ?? this.departureSlot),
      sortBy: sortBy ?? this.sortBy,
    );
  }

  static const empty = FlightFilterModel();

  @override
  List<Object?> get props => [
    minPrice, maxPrice, airlineCodes, stops,
    maxDuration, departureSlot, sortBy,
  ];
}