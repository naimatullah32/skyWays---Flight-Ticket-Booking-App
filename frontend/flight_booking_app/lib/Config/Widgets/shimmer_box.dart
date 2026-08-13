import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../../Utils/Extensions/context_extension.dart';
import '../AppColors/app_colors.dart';
import '../AppConstants/app_constants.dart';

class ShimmerBox extends StatelessWidget {
  final double width;
  final double height;
  final double radius;

  const ShimmerBox({
    super.key,
    this.width = double.infinity,
    required this.height,
    this.radius = AppConstants.radiusSm,
  });

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: context.isDark ? AppColors.darkCard : const Color(0xFFE8ECF3),
      highlightColor:
      context.isDark ? AppColors.darkField : const Color(0xFFF6F8FC),
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(radius),
        ),
      ),
    );
  }
}