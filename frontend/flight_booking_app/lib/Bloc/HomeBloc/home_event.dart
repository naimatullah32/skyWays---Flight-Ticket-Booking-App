import 'package:equatable/equatable.dart';

import '../../Models/airport_model..dart';
import '../../Utils/Enums/enums.dart';

abstract class HomeEvent extends Equatable {
  const HomeEvent();
  @override
  List<Object?> get props => [];
}

class HomeDataRequested extends HomeEvent {
  const HomeDataRequested();
}

class HomeRefreshed extends HomeEvent {
  const HomeRefreshed();
}

// ---------- Search card ----------

class HomeFromAirportChanged extends HomeEvent {
  final AirportModel airport;
  const HomeFromAirportChanged(this.airport);
  @override
  List<Object?> get props => [airport];
}

class HomeToAirportChanged extends HomeEvent {
  final AirportModel airport;
  const HomeToAirportChanged(this.airport);
  @override
  List<Object?> get props => [airport];
}

class HomeAirportsSwapped extends HomeEvent {
  const HomeAirportsSwapped();
}

class HomeDepartureDateChanged extends HomeEvent {
  final DateTime date;
  const HomeDepartureDateChanged(this.date);
  @override
  List<Object?> get props => [date];
}

class HomeReturnDateChanged extends HomeEvent {
  final DateTime? date;
  const HomeReturnDateChanged(this.date);
  @override
  List<Object?> get props => [date];
}

class HomeTripTypeChanged extends HomeEvent {
  final TripType tripType;
  const HomeTripTypeChanged(this.tripType);
  @override
  List<Object?> get props => [tripType];
}

class HomePassengersChanged extends HomeEvent {
  final int passengers;
  const HomePassengersChanged(this.passengers);
  @override
  List<Object?> get props => [passengers];
}

class HomeCabinClassChanged extends HomeEvent {
  final CabinClass cabinClass;
  const HomeCabinClassChanged(this.cabinClass);
  @override
  List<Object?> get props => [cabinClass];
}

class HomeSearchSubmitted extends HomeEvent {
  const HomeSearchSubmitted();
}

class HomeRecentSearchSelected extends HomeEvent {
  final int index;
  const HomeRecentSearchSelected(this.index);
  @override
  List<Object?> get props => [index];
}

class HomeRecentSearchesCleared extends HomeEvent {
  const HomeRecentSearchesCleared();
}

class HomeNavigationHandled extends HomeEvent {
  const HomeNavigationHandled();
}