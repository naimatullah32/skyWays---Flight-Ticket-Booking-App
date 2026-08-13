import 'package:equatable/equatable.dart';

class BookingQuoteModel extends Equatable {
  final double pricePerPassenger;
  final int passengerCount;
  final double basePrice;
  final double taxes;
  final double serviceFee;
  final double totalPrice;
  final int seatsAvailable;

  const BookingQuoteModel({
    this.pricePerPassenger = 0,
    this.passengerCount = 1,
    this.basePrice = 0,
    this.taxes = 0,
    this.serviceFee = 0,
    this.totalPrice = 0,
    this.seatsAvailable = 0,
  });

  factory BookingQuoteModel.fromJson(Map<String, dynamic> json) {
    double d(String key) => (json[key] as num?)?.toDouble() ?? 0;
    return BookingQuoteModel(
      pricePerPassenger: d('pricePerPassenger'),
      passengerCount: (json['passengerCount'] as num?)?.toInt() ?? 1,
      basePrice: d('basePrice'),
      taxes: d('taxes'),
      serviceFee: d('serviceFee'),
      totalPrice: d('totalPrice'),
      seatsAvailable: (json['seatsAvailable'] as num?)?.toInt() ?? 0,
    );
  }

  static const empty = BookingQuoteModel();
  bool get isEmpty => totalPrice == 0;

  @override
  List<Object?> get props =>
      [pricePerPassenger, passengerCount, basePrice, taxes, serviceFee, totalPrice];
}