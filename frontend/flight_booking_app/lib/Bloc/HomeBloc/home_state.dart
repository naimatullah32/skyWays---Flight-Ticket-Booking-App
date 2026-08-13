import 'package:equatable/equatable.dart';

import '../../Models/airport_model..dart';
import '../../Models/destination_model.dart';
import '../../Models/flight_model.dart';
import '../../Models/search_query_model.dart';
import '../../Utils/Enums/enums.dart';

class HomeState extends Equatable {
  final Status status;
  final List<AirportModel> airports;
  final List<DestinationModel> destinations;
  final List<FlightModel> recommended;
  final List<SearchQueryModel> recentSearches;
  final String message;

  // ---- Search form ----
  final AirportModel from;
  final AirportModel to;
  final DateTime departureDate;
  final DateTime? returnDate;
  final int passengers;
  final CabinClass cabinClass;
  final TripType tripType;

  // ---- Navigation trigger ----
  final SearchQueryModel? navigateToSearch;

  HomeState({
    this.status = Status.initial,
    this.airports = const [],
    this.destinations = const [],
    this.recommended = const [],
    this.recentSearches = const [],
    this.message = '',
    this.from = AirportModel.empty,
    this.to = AirportModel.empty,
    DateTime? departureDate,
    this.returnDate,
    this.passengers = 1,
    this.cabinClass = CabinClass.economy,
    this.tripType = TripType.oneWay,
    this.navigateToSearch,
  }) : departureDate = departureDate ?? DateTime.now();

  bool get isLoading => status == Status.loading;
  bool get canSearch => !from.isEmpty && !to.isEmpty && from.code != to.code;
  bool get isRoundTrip => tripType == TripType.roundTrip;

  SearchQueryModel get query => SearchQueryModel(
    from: from,
    to: to,
    departureDate: departureDate,
    returnDate: isRoundTrip ? returnDate : null,
    passengers: passengers,
    cabinClass: cabinClass,
    tripType: tripType,
  );

  HomeState copyWith({
    Status? status,
    List<AirportModel>? airports,
    List<DestinationModel>? destinations,
    List<FlightModel>? recommended,
    List<SearchQueryModel>? recentSearches,
    String? message,
    AirportModel? from,
    AirportModel? to,
    DateTime? departureDate,
    DateTime? returnDate,
    bool clearReturnDate = false,
    int? passengers,
    CabinClass? cabinClass,
    TripType? tripType,
    SearchQueryModel? navigateToSearch,
    bool clearNavigation = false,
  }) {
    return HomeState(
      status: status ?? this.status,
      airports: airports ?? this.airports,
      destinations: destinations ?? this.destinations,
      recommended: recommended ?? this.recommended,
      recentSearches: recentSearches ?? this.recentSearches,
      message: message ?? this.message,
      from: from ?? this.from,
      to: to ?? this.to,
      departureDate: departureDate ?? this.departureDate,
      returnDate: clearReturnDate ? null : (returnDate ?? this.returnDate),
      passengers: passengers ?? this.passengers,
      cabinClass: cabinClass ?? this.cabinClass,
      tripType: tripType ?? this.tripType,
      navigateToSearch:
      clearNavigation ? null : (navigateToSearch ?? this.navigateToSearch),
    );
  }

  @override
  List<Object?> get props => [
    status, airports, destinations, recommended, recentSearches, message,
    from, to, departureDate, returnDate, passengers, cabinClass, tripType,
    navigateToSearch,
  ];
}