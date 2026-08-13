import 'package:equatable/equatable.dart';

import '../../Models/flight_model.dart';
import '../../Models/passenger_model.dart';

abstract class BookingEvent extends Equatable {
  const BookingEvent();
  @override
  List<Object?> get props => [];
}

/// Flight Details khulte hi — quote mangwao
class BookingFlightSelected extends BookingEvent {
  final FlightModel flight;
  final int passengerCount;
  const BookingFlightSelected({
    required this.flight,
    this.passengerCount = 1,
  });
  @override
  List<Object?> get props => [flight, passengerCount];
}

/// Passenger form initialize
class BookingPassengerFormStarted extends BookingEvent {
  const BookingPassengerFormStarted();
}

class BookingPassengerUpdated extends BookingEvent {
  final int index;
  final PassengerModel passenger;
  const BookingPassengerUpdated({required this.index, required this.passenger});
  @override
  List<Object?> get props => [index, passenger];
}

class BookingSaveDetailsToggled extends BookingEvent {
  const BookingSaveDetailsToggled();
}

class BookingSubmitted extends BookingEvent {
  const BookingSubmitted();
}

class BookingReset extends BookingEvent {
  const BookingReset();
}