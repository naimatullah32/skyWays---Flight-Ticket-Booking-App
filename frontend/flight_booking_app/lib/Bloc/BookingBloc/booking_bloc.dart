import 'package:flutter_bloc/flutter_bloc.dart';

import '../../Data/Exceptions/app_exceptions.dart';
import '../../Models/passenger_model.dart';
import '../../Repository/Booking/booking_repository.dart';
import '../../Utils/Enums/enums.dart';
import 'booking_event.dart';
import 'booking_state.dart';

class BookingBloc extends Bloc<BookingEvent, BookingState> {
  final BookingRepository _repository;

  BookingBloc({required BookingRepository repository})
      : _repository = repository,
        super(const BookingState()) {
    on<BookingFlightSelected>(_onFlightSelected);
    on<BookingPassengerFormStarted>(_onFormStarted);
    on<BookingPassengerUpdated>(_onPassengerUpdated);
    on<BookingSaveDetailsToggled>(_onSaveToggled);
    on<BookingSubmitted>(_onSubmitted);
    on<BookingReset>(_onReset);
  }

  Future<void> _onFlightSelected(
      BookingFlightSelected e, Emitter<BookingState> emit) async {
    emit(state.copyWith(
      status: Status.loading,
      step: BookingStep.quote,
      flight: e.flight,
    ));

    try {
      final quote = await _repository.getQuote(
        flightId: e.flight.id,
        passengerCount: e.passengerCount,
      );
      emit(state.copyWith(status: Status.success, quote: quote));
    } on AppException catch (ex) {
      emit(state.copyWith(status: Status.failure, message: ex.message));
    } catch (_) {
      emit(state.copyWith(
          status: Status.failure, message: 'Unable to load pricing'));
    }
  }

  Future<void> _onFormStarted(
      BookingPassengerFormStarted e, Emitter<BookingState> emit) async {
    final count = state.quote.passengerCount;
    final saved = await _repository.getSavedPassenger();

    // Pehla passenger auto-fill, baqi khali
    final list = List.generate(
      count,
          (i) => i == 0 && saved != null ? saved : PassengerModel.empty,
    );

    emit(state.copyWith(
      step: BookingStep.passengers,
      passengers: list,
      status: Status.initial,
    ));
  }

  void _onPassengerUpdated(
      BookingPassengerUpdated e, Emitter<BookingState> emit) {
    if (e.index >= state.passengers.length) return;

    final updated = List<PassengerModel>.from(state.passengers);
    updated[e.index] = e.passenger;
    emit(state.copyWith(passengers: updated));
  }

  void _onSaveToggled(
      BookingSaveDetailsToggled e, Emitter<BookingState> emit) {
    emit(state.copyWith(saveDetails: !state.saveDetails));
  }

  Future<void> _onSubmitted(
      BookingSubmitted e, Emitter<BookingState> emit) async {
    if (state.flight == null) return;

    if (!state.allPassengersComplete) {
      emit(state.copyWith(
        status: Status.failure,
        message: 'Please complete all passenger details',
      ));
      return;
    }

    emit(state.copyWith(
        status: Status.loading, step: BookingStep.submitting, message: ''));

    try {
      final booking = await _repository.createBooking(
        flightId: state.flight!.id,
        passengers: state.passengers,
        cabinClass: state.flight!.cabinClass,
      );

      if (state.saveDetails && state.passengers.isNotEmpty) {
        await _repository.savePassenger(state.passengers.first);
      }

      emit(state.copyWith(
        status: Status.success,
        step: BookingStep.confirmed,
        booking: booking,
        message: 'Booking confirmed',
      ));
    } on AppException catch (ex) {
      emit(state.copyWith(
        status: Status.failure,
        step: BookingStep.passengers,
        message: ex.message,
      ));
    } catch (_) {
      emit(state.copyWith(
        status: Status.failure,
        step: BookingStep.passengers,
        message: 'Booking failed. Please try again.',
      ));
    }
  }

  void _onReset(BookingReset e, Emitter<BookingState> emit) {
    emit(const BookingState());
  }
}