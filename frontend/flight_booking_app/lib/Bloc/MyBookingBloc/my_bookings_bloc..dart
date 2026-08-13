import 'package:flutter_bloc/flutter_bloc.dart';

import '../../Data/Exceptions/app_exceptions.dart';
import '../../Repository/Booking/booking_repository.dart';
import '../../Utils/Enums/enums.dart';
import 'my_bookings_event.dart';
import 'my_bookings_state.dart';

class MyBookingsBloc extends Bloc<MyBookingsEvent, MyBookingsState> {
  final BookingRepository _repository;

  MyBookingsBloc({required BookingRepository repository})
      : _repository = repository,
        super(const MyBookingsState()) {
    on<MyBookingsRequested>(_onRequested);
    on<MyBookingsTabChanged>(_onTabChanged);
    on<MyBookingCancelRequested>(_onCancel);
    on<MyBookingsMessageCleared>(_onMessageCleared);
  }

  Future<void> _onRequested(
      MyBookingsRequested e, Emitter<MyBookingsState> emit) async {
    emit(state.copyWith(status: Status.loading));
    try {
      final bookings = await _repository.getMyBookings();
      emit(state.copyWith(
        status: bookings.isEmpty ? Status.empty : Status.success,
        allBookings: bookings,
      ));
    } on AppException catch (ex) {
      emit(state.copyWith(status: Status.failure, message: ex.message));
    } catch (_) {
      emit(state.copyWith(
          status: Status.failure, message: 'Unable to load bookings'));
    }
  }

  void _onTabChanged(MyBookingsTabChanged e, Emitter<MyBookingsState> emit) {
    emit(state.copyWith(tabIndex: e.index));
  }

  Future<void> _onCancel(
      MyBookingCancelRequested e, Emitter<MyBookingsState> emit) async {
    emit(state.copyWith(cancellingId: e.bookingId));
    try {
      final updated = await _repository.cancelBooking(e.bookingId);

      // List me us booking ko replace karo
      final list = state.allBookings
          .map((b) => b.id == updated.id ? updated : b)
          .toList();

      emit(state.copyWith(
        allBookings: list,
        message: 'Booking cancelled. Refund in 5-7 business days.',
        isSuccessMessage: true,
        clearCancelling: true,
      ));
    } on AppException catch (ex) {
      emit(state.copyWith(
        message: ex.message,
        isSuccessMessage: false,
        clearCancelling: true,
      ));
    } catch (_) {
      emit(state.copyWith(
        message: 'Unable to cancel booking',
        isSuccessMessage: false,
        clearCancelling: true,
      ));
    }
  }

  void _onMessageCleared(
      MyBookingsMessageCleared e, Emitter<MyBookingsState> emit) {
    emit(state.copyWith(message: ''));
  }
}