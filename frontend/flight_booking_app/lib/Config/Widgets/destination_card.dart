import 'package:flutter/material.dart';

import '../../../Config/AppColors/app_colors.dart';
import '../../../Config/AppConstants/app_constants.dart';
import '../../../Models/destination_model.dart';
import '../../../Utils/Extensions/context_extension.dart';
import '../../../Utils/Extensions/string_extension.dart';

class DestinationCard extends StatelessWidget {
  final DestinationModel destination;
  final VoidCallback? onTap;

  const DestinationCard({super.key, required this.destination, this.onTap});

  // Har city ko apna gradient — image na hone par bhi premium lagta hai
  List<Color> get _gradient {
    final palettes = [
      [const Color(0xFF0D2A54), const Color(0xFF2E6FB7)],
      [const Color(0xFF6A3093), const Color(0xFFA044FF)],
      [const Color(0xFF11998E), const Color(0xFF38EF7D)],
      [const Color(0xFFC94B4B), const Color(0xFFF39C6B)],
      [const Color(0xFF232526), const Color(0xFF5E6B7E)],
      [const Color(0xFF0F2027), const Color(0xFF2C5364)],
    ];
    return palettes[destination.code.hashCode.abs() % palettes.length];
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 168,
        margin: const EdgeInsets.only(right: AppConstants.spaceMd),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: _gradient,
          ),
          borderRadius: BorderRadius.circular(AppConstants.radiusLg),
        ),
        child: Stack(
          children: [
            Positioned(
              right: -22,
              top: -22,
              child: Icon(
                Icons.flight_rounded,
                size: 96,
                color: Colors.white.withValues(alpha: 0.10),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppConstants.spaceMd),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      destination.code,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        destination.city,
                        style: context.text.titleLarge?.copyWith(
                            color: Colors.white, fontSize: 18),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        destination.country,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.75),
                          fontSize: 12,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: AppConstants.spaceSm),
                      Text(
                        'from ${destination.minPrice.toPrice}',
                        style: const TextStyle(
                          color: AppColors.accent,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}