import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../Bloc/AuthBloc/auth_bloc.dart';
import '../../../Bloc/AuthBloc/auth_state.dart';
import '../../../Config/AppColors/app_colors.dart';
import '../../../Config/AppConstants/app_constants.dart';
import '../../../Config/AppRoutes/routes_name.dart';
import '../../../Utils/Extensions/context_extension.dart';
import '../../../Utils/Extensions/string_extension.dart';
import '../../Bloc/NavigationBloc/navigation_cubit.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key});

  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      buildWhen: (p, c) => p.user != c.user,
      builder: (context, state) {
        final name = state.user?.name ?? 'Traveller';

        return Row(
          children: [
            // ---- Avatar ----
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Text(
                name.initials,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
            ),
            const SizedBox(width: AppConstants.spaceMd),

            // ---- Greeting ----
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_greeting, style: context.text.bodySmall),
                  const SizedBox(height: 2),
                  Text(
                    name.split(' ').first,
                    style: context.text.titleMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),

            // ---- Notification ----
            _IconButton(
              icon: Icons.notifications_none_rounded,
              onTap: () => context.read<NavigationCubit>().changeTab(2),
            ),
          ],
        );
      },
    );
  }
}

class _IconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _IconButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.cardColor,
      borderRadius: BorderRadius.circular(AppConstants.radiusMd),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppConstants.radiusMd),
        child: Container(
          padding: const EdgeInsets.all(11),
          decoration: BoxDecoration(
            border: Border.all(color: context.borderColor),
            borderRadius: BorderRadius.circular(AppConstants.radiusMd),
          ),
          child: Icon(icon, size: 22),
        ),
      ),
    );
  }
}