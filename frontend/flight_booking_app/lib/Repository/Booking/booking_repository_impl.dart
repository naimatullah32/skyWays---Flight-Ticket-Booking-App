import '../../Data/Network/base_api_service.dart';
import '../../Models/booking_model.dart';
import '../../Models/booking_quote_model.dart';
import '../../Models/booking_stats_model.dart';
import '../../Models/passenger_model.dart';
import '../../Services/Storage/storage_service.dart';
import '../../Utils/AppUrls/app_urls.dart';
import 'booking_repository.dart';

class BookingRepositoryImpl implements BookingRepository {
  final BaseApiService _api;
  final StorageService _storage;

  BookingRepositoryImpl({
    required BaseApiService api,
    required StorageService storage,
  })  : _api = api,
        _storage = storage;

  @override
  Future<BookingQuoteModel> getQuote({
    required String flightId,
    required int passengerCount,
  }) async {
    final response = await _api.post(AppUrls.bookingQuote, body: {
      'flightId': flightId,
      'passengerCount': passengerCount,
    });
    return BookingQuoteModel.fromJson(
        Map<String, dynamic>.from(response['data']['quote']));
  }

  @override
  Future<BookingModel> createBooking({
    required String flightId,
    required List<PassengerModel> passengers,
    required String cabinClass,
  }) async {
    final response = await _api.post(AppUrls.bookings, body: {
      'flightId': flightId,
      'passengers': passengers.map((p) => p.toJson()).toList(),
      'cabinClass': cabinClass,
    });
    return BookingModel.fromJson(
        Map<String, dynamic>.from(response['data']['booking']));
  }

  @override
  Future<List<BookingModel>> getMyBookings({String? status}) async {
    final response = await _api.get(
      AppUrls.bookings,
      query: status == null ? null : {'status': status},
    );
    return (response['data']['bookings'] as List)
        .map((e) => BookingModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  @override
  Future<BookingModel> getBookingById(String id) async {
    final response = await _api.get(AppUrls.bookingDetails(id));
    return BookingModel.fromJson(
        Map<String, dynamic>.from(response['data']['booking']));
  }

  @override
  Future<BookingModel> cancelBooking(String id) async {
    final response = await _api.put(AppUrls.cancelBooking(id));
    return BookingModel.fromJson(
        Map<String, dynamic>.from(response['data']['booking']));
  }

  @override
  Future<PassengerModel?> getSavedPassenger() async {
    final json = _storage.getPassengerData();
    return json == null ? null : PassengerModel.fromJson(json);
  }
  @override
  Future<BookingStatsModel> getStats() async {
    final response = await _api.get(AppUrls.bookingStats);
    return BookingStatsModel.fromJson(
        Map<String, dynamic>.from(response['data']['stats']));
  }

  @override
  Future<void> savePassenger(PassengerModel passenger) =>
      _storage.savePassengerData(passenger.toJson());
}