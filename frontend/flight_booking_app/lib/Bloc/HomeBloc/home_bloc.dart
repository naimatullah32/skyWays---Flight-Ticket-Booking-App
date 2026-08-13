import 'package:flutter_bloc/flutter_bloc.dart';

import '../../Data/Exceptions/app_exceptions.dart';
import '../../Models/airport_model..dart';
import '../../Models/destination_model.dart';
import '../../Models/flight_model.dart';
import '../../Models/search_query_model.dart';
import '../../Repository/Home/home_repository.dart';
import '../../Utils/Enums/enums.dart';
import 'home_event.dart';
import 'home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final HomeRepository _repository;

  HomeBloc({required HomeRepository repository})
      : _repository = repository,
        super(HomeState()) {
    on<HomeDataRequested>(_onDataRequested);
    on<HomeRefreshed>(_onDataRequested);
    on<HomeFromAirportChanged>(_onFromChanged);
    on<HomeToAirportChanged>(_onToChanged);
    on<HomeAirportsSwapped>(_onSwapped);
    on<HomeDepartureDateChanged>(_onDepartureChanged);
    on<HomeReturnDateChanged>(_onReturnChanged);
    on<HomeTripTypeChanged>(_onTripTypeChanged);
    on<HomePassengersChanged>(_onPassengersChanged);
    on<HomeCabinClassChanged>(_onCabinChanged);
    on<HomeSearchSubmitted>(_onSearchSubmitted);
    on<HomeRecentSearchSelected>(_onRecentSelected);
    on<HomeRecentSearchesCleared>(_onRecentCleared);
    on<HomeNavigationHandled>(_onNavigationHandled);
  }

  Future<void> _onDataRequested(HomeEvent event, Emitter<HomeState> emit) async {
    emit(state.copyWith(status: Status.loading));
    try {
      // Sab Futures ek saath start — abhi await nahi
      final airportsFuture = _repository.getAirports();
      final destinationsFuture = _repository.getPopularDestinations();
      final recommendedFuture = _repository.getRecommendedFlights();
      final recentFuture = _repository.getRecentSearches();

      // Ab collect karo — types khud pata hain, cast nahi chahiye
      final airports = await airportsFuture;
      final destinations = await destinationsFuture;
      final recommended = await recommendedFuture;
      final recent = await recentFuture;

      emit(state.copyWith(
        status: Status.success,
        airports: airports,
        destinations: destinations,
        recommended: recommended,
        recentSearches: recent,
        from: state.from.isEmpty && airports.isNotEmpty ? airports.first : null,
        to: state.to.isEmpty && airports.length > 1 ? airports[1] : null,
      ));
    } on AppException catch (e) {
      emit(state.copyWith(status: Status.failure, message: e.message));
    } catch (_) {
      emit(state.copyWith(
          status: Status.failure, message: 'Unable to load. Pull to refresh.'));
    }
  }

  void _onFromChanged(HomeFromAirportChanged e, Emitter<HomeState> emit) {
    // Agar From == To ho jaye to To ko swap kar do
    if (e.airport.code == state.to.code) {
      emit(state.copyWith(from: e.airport, to: state.from));
    } else {
      emit(state.copyWith(from: e.airport));
    }
  }

  void _onToChanged(HomeToAirportChanged e, Emitter<HomeState> emit) {
    if (e.airport.code == state.from.code) {
      emit(state.copyWith(to: e.airport, from: state.to));
    } else {
      emit(state.copyWith(to: e.airport));
    }
  }

  void _onSwapped(HomeAirportsSwapped e, Emitter<HomeState> emit) {
    emit(state.copyWith(from: state.to, to: state.from));
  }

  void _onDepartureChanged(HomeDepartureDateChanged e, Emitter<HomeState> emit) {
    // Return date departure se pehle nahi ho sakti
    final clearReturn =
        state.returnDate != null && state.returnDate!.isBefore(e.date);
    emit(state.copyWith(
      departureDate: e.date,
      clearReturnDate: clearReturn,
    ));
  }

  void _onReturnChanged(HomeReturnDateChanged e, Emitter<HomeState> emit) {
    emit(state.copyWith(
      returnDate: e.date,
      clearReturnDate: e.date == null,
    ));
  }

  void _onTripTypeChanged(HomeTripTypeChanged e, Emitter<HomeState> emit) {
    emit(state.copyWith(
      tripType: e.tripType,
      clearReturnDate: e.tripType == TripType.oneWay,
    ));
  }

  void _onPassengersChanged(HomePassengersChanged e, Emitter<HomeState> emit) {
    final count = e.passengers.clamp(1, 9);
    emit(state.copyWith(passengers: count));
  }

  void _onCabinChanged(HomeCabinClassChanged e, Emitter<HomeState> emit) {
    emit(state.copyWith(cabinClass: e.cabinClass));
  }

  Future<void> _onSearchSubmitted(
      HomeSearchSubmitted e, Emitter<HomeState> emit) async {
    if (!state.canSearch) {
      emit(state.copyWith(
        status: Status.failure,
        message: 'Please select both departure and arrival airports',
      ));
      return;
    }

    final query = state.query;
    await _repository.addRecentSearch(query);
    final recent = await _repository.getRecentSearches();

    emit(state.copyWith(
      status: Status.success,
      recentSearches: recent,
      navigateToSearch: query,
    ));
  }

  void _onRecentSelected(HomeRecentSearchSelected e, Emitter<HomeState> emit) {
    if (e.index >= state.recentSearches.length) return;
    final q = state.recentSearches[e.index];

    emit(state.copyWith(
      from: q.from,
      to: q.to,
      // Purani date guzar chuki ho to aaj ki date
      departureDate: q.departureDate.isBefore(DateTime.now())
          ? DateTime.now()
          : q.departureDate,
      passengers: q.passengers,
      cabinClass: q.cabinClass,
      tripType: q.tripType,
    ));
  }

  Future<void> _onRecentCleared(
      HomeRecentSearchesCleared e, Emitter<HomeState> emit) async {
    await _repository.clearRecentSearches();
    emit(state.copyWith(recentSearches: []));
  }

  void _onNavigationHandled(HomeNavigationHandled e, Emitter<HomeState> emit) {
    emit(state.copyWith(clearNavigation: true));
  }
}