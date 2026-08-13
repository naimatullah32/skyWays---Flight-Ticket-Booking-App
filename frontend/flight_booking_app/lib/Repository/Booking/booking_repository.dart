import '../../Models/booking_model.dart';
import '../../Models/booking_quote_model.dart';
import '../../Models/booking_stats_model.dart';
import '../../Models/passenger_model.dart';

abstract class BookingRepository {
  Future<BookingQuoteModel> getQuote({
    required String flightId,
    required int passengerCount,
  });

  Future<BookingModel> createBooking({
    required String flightId,
    required List<PassengerModel> passengers,
    required String cabinClass,
  });

  Future<List<BookingModel>> getMyBookings({String? status});

  Future<BookingModel> getBookingById(String id);

  Future<BookingModel> cancelBooking(String id);

  /// Passenger form auto-fill ke liye
  Future<PassengerModel?> getSavedPassenger();
  Future<void> savePassenger(PassengerModel passenger);
  Future<BookingStatsModel> getStats();
}