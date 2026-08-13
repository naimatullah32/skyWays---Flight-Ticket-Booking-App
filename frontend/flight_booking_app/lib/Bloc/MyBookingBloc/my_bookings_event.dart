import 'package:equatable/equatable.dart';

abstract class MyBookingsEvent extends Equatable {
  const MyBookingsEvent();
  @override
  List<Object?> get props => [];
}

class MyBookingsRequested extends MyBookingsEvent {
  const MyBookingsRequested();
}

class MyBookingsTabChanged extends MyBookingsEvent {
  final int index; // 0 = upcoming, 1 = past, 2 = cancelled
  const MyBookingsTabChanged(this.index);
  @override
  List<Object?> get props => [index];
}

class MyBookingCancelRequested extends MyBookingsEvent {
  final String bookingId;
  const MyBookingCancelRequested(this.bookingId);
  @override
  List<Object?> get props => [bookingId];
}

class MyBookingsMessageCleared extends MyBookingsEvent {
  const MyBookingsMessageCleared();
}