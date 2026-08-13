import 'package:flutter/material.dart';

import '../../../Config/AppColors/app_colors.dart';
import '../../../Config/AppConstants/app_constants.dart';
import '../../../Models/booking_quote_model.dart';
import '../../../Utils/Extensions/context_extension.dart';
import '../../../Utils/Extensions/string_extension.dart';

class PriceBreakdown extends StatelessWidget {
  final BookingQuoteModel quote;
  const PriceBreakdown({super.key, required this.quote});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _Row(
          label:
          'Base fare × ${quote.passengerCount} ${quote.passengerCount == 1 ? 'passenger' : 'passengers'}',
          value: quote.basePrice.toPrice,
        ),
        _Row(label: 'Taxes & fees', value: quote.taxes.toPrice),
        _Row(label: 'Service charge', value: quote.serviceFee.toPrice),
        Divider(
            height: AppConstants.spaceLg, color: context.borderColor),
        _Row(
          label: 'Total',
          value: quote.totalPrice.toPrice,
          isTotal: true,
        ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  final String label;
  final String value;
  final bool isTotal;

  const _Row({required this.label, required this.value, this.isTotal = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: isTotal ? context.text.titleMedium : context.text.bodyMedium,
          ),
          Text(
            value,
            style: isTotal
                ? context.text.titleLarge
                ?.copyWith(color: AppColors.accent, fontSize: 20)
                : context.text.bodyLarge,
          ),
        ],
      ),
    );
  }
}