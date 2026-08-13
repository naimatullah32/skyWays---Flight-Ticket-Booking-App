import 'package:flutter/material.dart';

import '../../Utils/Extensions/context_extension.dart';
import '../AppColors/app_colors.dart';
import '../AppConstants/app_constants.dart';

class AuthHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;

  const AuthHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.icon = Icons.flight_takeoff_rounded,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 58,
          height: 58,
          decoration: BoxDecoration(
            gradient: AppColors.primaryGradient,
            borderRadius: BorderRadius.circular(AppConstants.radiusMd),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.25),
                blurRadius: 16,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Icon(icon, color: Colors.white, size: 30),
        ),
        const SizedBox(height: AppConstants.spaceLg),
        Text(title, style: context.text.displayLarge?.copyWith(fontSize: 28)),
        const SizedBox(height: AppConstants.spaceSm),
        Text(subtitle, style: context.text.bodyMedium?.copyWith(height: 1.5)),
      ],
    );
  }
}