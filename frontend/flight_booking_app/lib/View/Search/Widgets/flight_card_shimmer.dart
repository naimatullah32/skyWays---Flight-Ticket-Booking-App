import 'package:flutter/material.dart';

import '../../../Config/AppConstants/app_constants.dart';
import '../../../Config/Widgets/shimmer_box.dart';
import '../../../Utils/Extensions/context_extension.dart';

class FlightCardShimmer extends StatelessWidget {
  const FlightCardShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppConstants.spaceMd),
      padding: const EdgeInsets.all(AppConstants.spaceMd),
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(AppConstants.radiusLg),
        border: Border.all(color: context.borderColor),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ShimmerBox(width: 38, height: 38),
              SizedBox(width: AppConstants.spaceSm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ShimmerBox(width: 130, height: 13),
                    SizedBox(height: 6),
                    ShimmerBox(width: 90, height: 11),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: AppConstants.spaceLg),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              ShimmerBox(width: 62, height: 40),
              ShimmerBox(width: 88, height: 28),
              ShimmerBox(width: 62, height: 40),
            ],
          ),
          SizedBox(height: AppConstants.spaceLg),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              ShimmerBox(width: 100, height: 34),
              ShimmerBox(width: 68, height: 22),
            ],
          ),
        ],
      ),
    );
  }
}