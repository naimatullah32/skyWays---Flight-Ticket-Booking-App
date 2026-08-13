import 'package:equatable/equatable.dart';

import '../../Models/booking_model.dart';
import '../../Models/booking_quote_model.dart';
import '../../Models/flight_model.dart';
import '../../Models/passenger_model.dart';
import '../../Utils/Enums/enums.dart';

enum BookingStep { quote, passengers, submitting, confirmed }

class BookingState extends Equatable {
  final Status status;
  final BookingStep step;

  final FlightModel? flight;
  final BookingQuoteModel quote;
  final List<PassengerModel> passengers;
  final BookingModel? booking;

  final bool saveDetails;
  final String message;

  const BookingState({
    this.status = Status.initial,
    this.step = BookingStep.quote,
    this.flight,
    this.quote = BookingQuoteModel.empty,
    this.passengers = const [],
    this.booking,
    this.saveDetails = true,
    this.message = '',
  });

  bool get isLoading => status == Status.loading;

  bool get allPassengersComplete =>
      passengers.isNotEmpty && passengers.every((p) => p.isComplete);

  BookingState copyWith({
    Status? status,
    BookingStep? step,
    FlightModel? flight,
    BookingQuoteModel? quote,
    List<PassengerModel>? passengers,
    BookingModel? booking,
    bool? saveDetails,
    String? message,
  }) {
    return BookingState(
      status: status ?? this.status,
      step: step ?? this.step,
      flight: flight ?? this.flight,
      quote: quote ?? this.quote,
      passengers: passengers ?? this.passengers,
      booking: booking ?? this.booking,
      saveDetails: saveDetails ?? this.saveDetails,
      message: message ?? this.message,
    );
  }

  @override
  List<Object?> get props => [
    status, step, flight, quote, passengers, booking, saveDetails, message,
  ];
}