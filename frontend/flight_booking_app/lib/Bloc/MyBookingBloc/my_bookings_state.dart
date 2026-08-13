import 'package:equatable/equatable.dart';

import '../../Models/booking_model.dart';
import '../../Utils/Enums/enums.dart';

class MyBookingsState extends Equatable {
  final Status status;
  final List<BookingModel> allBookings;
  final int tabIndex;
  final String message;
  final bool isSuccessMessage;
  final String? cancellingId;

  const MyBookingsState({
    this.status = Status.initial,
    this.allBookings = const [],
    this.tabIndex = 0,
    this.message = '',
    this.isSuccessMessage = false,
    this.cancellingId,
  });

  bool get isLoading => status == Status.loading;

  List<BookingModel> get upcoming =>
      allBookings.where((b) => b.isUpcoming).toList();

  List<BookingModel> get past => allBookings
      .where((b) =>
  !b.isCancelled &&
      b.flight != null &&
      b.flight!.departureTime.isBefore(DateTime.now()))
      .toList();

  List<BookingModel> get cancelled =>
      allBookings.where((b) => b.isCancelled).toList();

  List<BookingModel> get currentTabBookings => switch (tabIndex) {
    0 => upcoming,
    1 => past,
    _ => cancelled,
  };

  MyBookingsState copyWith({
    Status? status,
    List<BookingModel>? allBookings,
    int? tabIndex,
    String? message,
    bool? isSuccessMessage,
    String? cancellingId,
    bool clearCancelling = false,
  }) {
    return MyBookingsState(
      status: status ?? this.status,
      allBookings: allBookings ?? this.allBookings,
      tabIndex: tabIndex ?? this.tabIndex,
      message: message ?? this.message,
      isSuccessMessage: isSuccessMessage ?? this.isSuccessMessage,
      cancellingId: clearCancelling ? null : (cancellingId ?? this.cancellingId),
    );
  }

  @override
  List<Object?> get props =>
      [status, allBookings, tabIndex, message, isSuccessMessage, cancellingId];
}