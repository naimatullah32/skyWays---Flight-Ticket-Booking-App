import 'package:equatable/equatable.dart';

import '../Utils/Enums/enums.dart';
import 'flight_model.dart';
import 'passenger_model.dart';

class BookingModel extends Equatable {
  final String id;
  final String bookingId;
  final FlightModel? flight;
  final List<PassengerModel> passengers;
  final String cabinClass;
  final BookingStatus status;

  final double basePrice;
  final double taxes;
  final double serviceFee;
  final double totalPrice;

  final DateTime createdAt;
  final DateTime? cancelledAt;

  const BookingModel({
    required this.id,
    required this.bookingId,
    this.flight,
    this.passengers = const [],
    this.cabinClass = 'economy',
    this.status = BookingStatus.pending,
    this.basePrice = 0,
    this.taxes = 0,
    this.serviceFee = 0,
    this.totalPrice = 0,
    required this.createdAt,
    this.cancelledAt,
  });

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    // flightId populate ho to object, warna sirf string id
    final flightRaw = json['flightId'];
    final flight = flightRaw is Map
        ? FlightModel.fromJson(Map<String, dynamic>.from(flightRaw))
        : null;

    double d(String key) => (json[key] as num?)?.toDouble() ?? 0;

    return BookingModel(
      id: json['_id']?.toString() ?? '',
      bookingId: json['bookingId']?.toString() ?? '',
      flight: flight,
      passengers: (json['passengers'] as List?)
          ?.map((e) => PassengerModel.fromJson(Map<String, dynamic>.from(e)))
          .toList() ??
          const [],
      cabinClass: json['cabinClass']?.toString() ?? 'economy',
      status: BookingStatusX.fromString(json['status']?.toString()),
      basePrice: d('basePrice'),
      taxes: d('taxes'),
      serviceFee: d('serviceFee'),
      totalPrice: d('totalPrice'),
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '')
          ?.toLocal() ??
          DateTime.now(),
      cancelledAt:
      DateTime.tryParse(json['cancelledAt']?.toString() ?? '')?.toLocal(),
    );
  }

  bool get isCancelled => status == BookingStatus.cancelled;
  bool get isConfirmed => status == BookingStatus.confirmed;

  bool get isUpcoming =>
      flight != null &&
          flight!.departureTime.isAfter(DateTime.now()) &&
          !isCancelled;

  /// 24 ghante ke andar cancel nahi ho sakti
  bool get canCancel {
    if (isCancelled || flight == null) return false;
    return flight!.departureTime.difference(DateTime.now()).inHours >= 24;
  }

  /// QR code ka data
  String get ticketData =>
      'SKYWAYS|$bookingId|${flight?.flightNumber ?? ''}|'
          '${passengers.length}|${flight?.departure.code ?? ''}-${flight?.arrival.code ?? ''}';

  @override
  List<Object?> get props => [id, bookingId, status, totalPrice];
}