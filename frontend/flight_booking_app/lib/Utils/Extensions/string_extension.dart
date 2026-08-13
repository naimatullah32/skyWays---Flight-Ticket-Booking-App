import 'package:intl/intl.dart';

extension StringX on String {
  String get capitalized =>
      isEmpty ? this : '${this[0].toUpperCase()}${substring(1)}';

  /// "Ahmed Raza" → "AR"
  String get initials {
    final parts = trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }
}

extension PriceX on num {
  String get toPrice =>
      NumberFormat.currency(symbol: '\$', decimalDigits: 0).format(this);
}