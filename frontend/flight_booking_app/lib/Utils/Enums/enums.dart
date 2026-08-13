import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

enum CabinClass { economy, premiumEconomy, business, first }
enum DepartureSlot { morning, afternoon, evening, night }


extension DepartureSlotX on DepartureSlot {
  String get label => switch (this) {
    DepartureSlot.morning => 'Morning',
    DepartureSlot.afternoon => 'Afternoon',
    DepartureSlot.evening => 'Evening',
    DepartureSlot.night => 'Night',
  };

  String get timeRange => switch (this) {
    DepartureSlot.morning => '05:00 - 12:00',
    DepartureSlot.afternoon => '12:00 - 17:00',
    DepartureSlot.evening => '17:00 - 21:00',
    DepartureSlot.night => '21:00 - 05:00',
  };

  String get apiValue => name;

  IconData get icon => switch (this) {
    DepartureSlot.morning => Icons.wb_twilight_rounded,
    DepartureSlot.afternoon => Icons.wb_sunny_rounded,
    DepartureSlot.evening => Icons.wb_incandescent_rounded,
    DepartureSlot.night => Icons.nights_stay_rounded,
  };
}

extension CabinClassX on CabinClass {
  String get label => switch (this) {
    CabinClass.economy => 'Economy',
    CabinClass.premiumEconomy => 'Premium Economy',
    CabinClass.business => 'Business',
    CabinClass.first => 'First Class',
  };

  String get apiValue => switch (this) {
    CabinClass.economy => 'economy',
    CabinClass.premiumEconomy => 'premium_economy',
    CabinClass.business => 'business',
    CabinClass.first => 'first',
  };
}

enum TripType { oneWay, roundTrip }

extension TripTypeX on TripType {
  String get label => this == TripType.oneWay ? 'One Way' : 'Round Trip';
}

enum BookingStatus { confirmed, pending, cancelled, completed }

extension BookingStatusX on BookingStatus {
  String get label => switch (this) {
    BookingStatus.confirmed => 'Confirmed',
    BookingStatus.pending => 'Pending',
    BookingStatus.cancelled => 'Cancelled',
    BookingStatus.completed => 'Completed',
  };

  static BookingStatus fromString(String? value) => switch (value) {
    'confirmed' => BookingStatus.confirmed,
    'cancelled' => BookingStatus.cancelled,
    'completed' => BookingStatus.completed,
    _ => BookingStatus.pending,
  };
}

/// Har Bloc state me reuse hone wala status
enum Status { initial, loading, success, empty, failure }

enum SortOption { priceLowToHigh, priceHighToLow, durationShortest, departureEarliest }

extension SortOptionX on SortOption {
  String get label => switch (this) {
    SortOption.priceLowToHigh => 'Price: Low to High',
    SortOption.priceHighToLow => 'Price: High to Low',
    SortOption.durationShortest => 'Shortest Duration',
    SortOption.departureEarliest => 'Earliest Departure',
  };
}