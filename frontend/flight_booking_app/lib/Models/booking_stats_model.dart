import 'package:equatable/equatable.dart';

class BookingStatsModel extends Equatable {
  final int totalBookings;
  final double totalSpent;
  final int upcoming;
  final int countriesVisited;

  const BookingStatsModel({
    this.totalBookings = 0,
    this.totalSpent = 0,
    this.upcoming = 0,
    this.countriesVisited = 0,
  });

  factory BookingStatsModel.fromJson(Map<String, dynamic> json) {
    return BookingStatsModel(
      totalBookings: (json['totalBookings'] as num?)?.toInt() ?? 0,
      totalSpent: (json['totalSpent'] as num?)?.toDouble() ?? 0,
      upcoming: (json['upcoming'] as num?)?.toInt() ?? 0,
      countriesVisited: (json['countriesVisited'] as num?)?.toInt() ?? 0,
    );
  }

  static const empty = BookingStatsModel();

  @override
  List<Object?> get props =>
      [totalBookings, totalSpent, upcoming, countriesVisited];
}