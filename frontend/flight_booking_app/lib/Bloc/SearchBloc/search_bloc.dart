import 'package:flutter_bloc/flutter_bloc.dart';

import '../../Data/Exceptions/app_exceptions.dart';
import '../../Models/flight_filter_model.dart';
import '../../Repository/Flights/flight_repository.dart';
import '../../Utils/Enums/enums.dart';
import 'search_event.dart';
import 'search_state.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';

class SearchBloc extends Bloc<SearchEvent, SearchState> {
  final FlightRepository _repository;

  SearchBloc({required FlightRepository repository})
      : _repository = repository,
        super(const SearchState()) {
    on<SearchStarted>(_onStarted);
    on<SearchRefreshed>(_onRefreshed);
    // droppable: purani request chal rahi ho to nayi ignore
    on<SearchNextPageRequested>(_onNextPage, transformer: droppable());
    on<SearchFilterApplied>(_onFilterApplied);
    on<SearchFilterCleared>(_onFilterCleared);
    on<SearchSortChanged>(_onSortChanged);
    on<SearchDateChanged>(_onDateChanged);
  }

  Future<void> _onStarted(SearchStarted e, Emitter<SearchState> emit) async {
    emit(state.copyWith(status: Status.loading, query: e.query));
    await _fetch(emit, resetPage: true);

    // Metadata background me — search block nahi karta
    try {
      final meta = await _repository.getFilterMeta(e.query);
      emit(state.copyWith(meta: meta));
    } catch (_) {
      // meta fail ho to filters basic rahenge — koi baat nahi
    }
  }

  Future<void> _onRefreshed(SearchRefreshed e, Emitter<SearchState> emit) async {
    emit(state.copyWith(status: Status.loading));
    await _fetch(emit, resetPage: true);
  }

  Future<void> _onFilterApplied(
      SearchFilterApplied e, Emitter<SearchState> emit) async {
    emit(state.copyWith(status: Status.loading, filter: e.filter));
    await _fetch(emit, resetPage: true);
  }

  Future<void> _onFilterCleared(
      SearchFilterCleared e, Emitter<SearchState> emit) async {
    emit(state.copyWith(
      status: Status.loading,
      filter: FlightFilterModel(sortBy: state.filter.sortBy),
    ));
    await _fetch(emit, resetPage: true);
  }

  Future<void> _onSortChanged(
      SearchSortChanged e, Emitter<SearchState> emit) async {
    emit(state.copyWith(
      status: Status.loading,
      filter: state.filter.copyWith(sortBy: e.sortBy),
    ));
    await _fetch(emit, resetPage: true);
  }

  Future<void> _onDateChanged(
      SearchDateChanged e, Emitter<SearchState> emit) async {
    if (state.query == null) return;
    final newQuery = state.query!.copyWith(departureDate: e.date);
    emit(state.copyWith(status: Status.loading, query: newQuery));
    await _fetch(emit, resetPage: true);

    try {
      final meta = await _repository.getFilterMeta(newQuery);
      emit(state.copyWith(meta: meta));
    } catch (_) {}
  }

  Future<void> _onNextPage(
      SearchNextPageRequested e, Emitter<SearchState> emit) async {
    if (!state.hasMore || state.isLoadingMore || state.isLoading) return;

    emit(state.copyWith(isLoadingMore: true));
    try {
      final response = await _repository.searchFlights(
        query: state.query!,
        filter: state.filter,
        page: state.page + 1,
      );
      emit(state.copyWith(
        flights: [...state.flights, ...response.flights],
        page: response.page,
        totalPages: response.totalPages,
        isLoadingMore: false,
      ));
    } catch (_) {
      emit(state.copyWith(isLoadingMore: false));
    }
  }

  /// Search ka common logic — duplicate code se bachne ke liye
  Future<void> _fetch(Emitter<SearchState> emit, {bool resetPage = false}) async {
    if (state.query == null) return;

    try {
      final response = await _repository.searchFlights(
        query: state.query!,
        filter: state.filter,
        page: resetPage ? 1 : state.page,
      );

      emit(state.copyWith(
        status: response.flights.isEmpty ? Status.empty : Status.success,
        flights: response.flights,
        page: response.page,
        totalPages: response.totalPages,
        total: response.total,
        message: '',
      ));
    } on AppException catch (e) {
      emit(state.copyWith(status: Status.failure, message: e.message));
    } catch (_) {
      emit(state.copyWith(
        status: Status.failure,
        message: 'Unable to load flights. Please try again.',
      ));
    }
  }
}