import 'package:flutter/material.dart';

import '../../Utils/Extensions/context_extension.dart';
import '../AppColors/app_colors.dart';
import '../AppConstants/app_constants.dart';
import '../Components/custom_button.dart';

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  const EmptyState({
    super.key,
    this.icon = Icons.inbox_rounded,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spaceXl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 44, color: AppColors.primary),
            ),
            const SizedBox(height: AppConstants.spaceLg),
            Text(title,
                textAlign: TextAlign.center, style: context.text.titleLarge),
            const SizedBox(height: AppConstants.spaceSm),
            Text(message,
                textAlign: TextAlign.center,
                style: context.text.bodyMedium?.copyWith(height: 1.5)),
            if (actionLabel != null) ...[
              const SizedBox(height: AppConstants.spaceLg),
              SizedBox(
                width: 200,
                child: CustomButton(
                  text: actionLabel!,
                  isOutlined: true,
                  onPressed: onAction,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}