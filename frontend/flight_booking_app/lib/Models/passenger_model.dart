import 'package:equatable/equatable.dart';

class PassengerModel extends Equatable {
  final String fullName;
  final String email;
  final String phone;
  final String passportNumber;
  final String seatNumber;

  const PassengerModel({
    required this.fullName,
    required this.email,
    required this.phone,
    required this.passportNumber,
    this.seatNumber = '',
  });

  factory PassengerModel.fromJson(Map<String, dynamic> json) {
    return PassengerModel(
      fullName: json['fullName']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      passportNumber: json['passportNumber']?.toString() ?? '',
      seatNumber: json['seatNumber']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'fullName': fullName.trim(),
    'email': email.trim().toLowerCase(),
    'phone': phone.trim(),
    'passportNumber': passportNumber.trim().toUpperCase(),
  };

  bool get isComplete =>
      fullName.trim().isNotEmpty &&
          email.trim().isNotEmpty &&
          phone.trim().isNotEmpty &&
          passportNumber.trim().isNotEmpty;

  static const empty = PassengerModel(
      fullName: '', email: '', phone: '', passportNumber: '');

  PassengerModel copyWith({
    String? fullName,
    String? email,
    String? phone,
    String? passportNumber,
    String? seatNumber,
  }) {
    return PassengerModel(
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      passportNumber: passportNumber ?? this.passportNumber,
      seatNumber: seatNumber ?? this.seatNumber,
    );
  }

  @override
  List<Object?> get props =>
      [fullName, email, phone, passportNumber, seatNumber];
}