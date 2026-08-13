import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../Bloc/AuthBloc/auth_bloc.dart';
import '../../Bloc/AuthBloc/auth_event.dart';
import '../../Bloc/AuthBloc/auth_state.dart';
import '../../Bloc/ProfileBloc/profile_bloc.dart';
import '../../Bloc/ProfileBloc/profile_event.dart';
import '../../Bloc/ProfileBloc/profile_state.dart';
import '../../Bloc/ThemeBloc/theme_bloc.dart';
import '../../Bloc/ThemeBloc/theme_event.dart';
import '../../Bloc/ThemeBloc/theme_state.dart';
import '../../Config/AppColors/app_colors.dart';
import '../../Config/AppConstants/app_constants.dart';
import '../../Config/AppRoutes/routes_name.dart';
import '../../Repository/Booking/booking_repository.dart';
import '../../Repository/Profile/profile_repository.dart';
import '../../Utils/Enums/enums.dart';
import '../../Utils/Extensions/context_extension.dart';
import '../../Utils/Extensions/string_extension.dart';
import '../../Utils/Helpers/service_locator.dart';
import 'Widgets/change_password_sheet.dart';
import 'Widgets/edit_profile_sheet.dart';


class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ProfileBloc(
        profileRepository: getIt<ProfileRepository>(),
        bookingRepository: getIt<BookingRepository>(),
      )..add(const ProfileRequested()),
      child: const _ProfileView(),
    );
  }
}

class _ProfileView extends StatelessWidget {
  const _ProfileView();

  void _confirmLogout(BuildContext context) {
    final authBloc = context.read<AuthBloc>();
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Log Out?'),
        content: const Text('You will need to sign in again to book flights.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              authBloc.add(const AuthLogoutRequested());
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Log Out'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: MultiBlocListener(
        listeners: [
          BlocListener<ProfileBloc, ProfileState>(
            listenWhen: (p, c) =>
            p.status != c.status && c.message.isNotEmpty,
            listener: (context, state) {
              if (state.status == Status.success ||
                  state.status == Status.failure) {
                context.showSnack(state.message,
                    isError: state.status == Status.failure);
                context.read<ProfileBloc>().add(const ProfileStatusReset());
              }
            },
          ),
          BlocListener<AuthBloc, AuthState>(
            listenWhen: (p, c) =>
            c.action == AuthAction.logout && c.status == Status.success,
            listener: (context, _) => Navigator.pushNamedAndRemoveUntil(
                context, RoutesName.login, (_) => false),
          ),
        ],
        child: BlocBuilder<ProfileBloc, ProfileState>(
          builder: (context, state) {
            return ListView(
              padding: const EdgeInsets.all(AppConstants.spaceMd),
              children: [
                const _ProfileHeader(),
                const SizedBox(height: AppConstants.spaceMd),

                _StatsRow(state: state),
                const SizedBox(height: AppConstants.spaceLg),

                _SectionLabel('Account'),
                _MenuTile(
                  icon: Icons.person_outline_rounded,
                  title: 'Edit Profile',
                  subtitle: 'Update your name and phone',
                  onTap: () => showEditProfileSheet(context),
                ),
                _MenuTile(
                  icon: Icons.lock_outline_rounded,
                  title: 'Change Password',
                  subtitle: 'Update your account password',
                  onTap: () => showChangePasswordSheet(context),
                ),
                _MenuTile(
                  icon: Icons.receipt_long_rounded,
                  title: 'My Bookings',
                  subtitle: 'View and manage your trips',
                  onTap: () =>
                      Navigator.pushNamed(context, RoutesName.myBookings),
                ),

                const SizedBox(height: AppConstants.spaceLg),
                _SectionLabel('Preferences'),
                const _ThemeTile(),
                _MenuTile(
                  icon: Icons.notifications_none_rounded,
                  title: 'Notifications',
                  subtitle: 'Booking updates and offers',
                  onTap: () =>
                      Navigator.pushNamed(context, RoutesName.notifications),
                ),

                const SizedBox(height: AppConstants.spaceLg),
                _SectionLabel('About'),
                _MenuTile(
                  icon: Icons.info_outline_rounded,
                  title: 'App Version',
                  subtitle: '1.0.0',
                  showArrow: false,
                  onTap: null,
                ),

                const SizedBox(height: AppConstants.spaceLg),
                _MenuTile(
                  icon: Icons.logout_rounded,
                  title: 'Log Out',
                  isDestructive: true,
                  showArrow: false,
                  onTap: () => _confirmLogout(context),
                ),
                const SizedBox(height: AppConstants.spaceXl),
              ],
            );
          },
        ),
      ),
    );
  }
}

// ---------------- Widgets ----------------

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProfileBloc, ProfileState>(
      buildWhen: (p, c) => p.user != c.user,
      builder: (context, state) {
        final user = state.user;

        return Container(
          padding: const EdgeInsets.all(AppConstants.spaceLg),
          decoration: BoxDecoration(
            gradient: AppColors.primaryGradient,
            borderRadius: BorderRadius.circular(AppConstants.radiusLg),
          ),
          child: Row(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  shape: BoxShape.circle,
                  border: Border.all(
                      color: Colors.white.withValues(alpha: 0.3), width: 2),
                ),
                alignment: Alignment.center,
                child: Text(
                  (user?.name ?? 'U').initials,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(width: AppConstants.spaceMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user?.name ?? 'Loading...',
                      style: context.text.titleLarge
                          ?.copyWith(color: Colors.white),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      user?.email ?? '',
                      style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.75),
                          fontSize: 13),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (user?.phone.isNotEmpty == true)
                      Text(
                        user!.phone,
                        style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.6),
                            fontSize: 12),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _StatsRow extends StatelessWidget {
  final ProfileState state;
  const _StatsRow({required this.state});

  @override
  Widget build(BuildContext context) {
    final stats = state.stats;
    return Row(
      children: [
        _StatBox(
            label: 'Trips',
            value: '${stats.totalBookings}',
            icon: Icons.flight_rounded),
        const SizedBox(width: AppConstants.spaceSm),
        _StatBox(
            label: 'Upcoming',
            value: '${stats.upcoming}',
            icon: Icons.event_available_rounded),
        const SizedBox(width: AppConstants.spaceSm),
        _StatBox(
            label: 'Countries',
            value: '${stats.countriesVisited}',
            icon: Icons.public_rounded),
      ],
    );
  }
}

class _StatBox extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _StatBox({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: AppConstants.spaceMd),
        decoration: BoxDecoration(
          color: context.cardColor,
          borderRadius: BorderRadius.circular(AppConstants.radiusMd),
          border: Border.all(color: context.borderColor),
        ),
        child: Column(
          children: [
            Icon(icon, size: 20, color: AppColors.accent),
            const SizedBox(height: 6),
            Text(value,
                style: context.text.titleLarge?.copyWith(fontSize: 19)),
            Text(label, style: context.text.bodySmall),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
          left: 4, bottom: AppConstants.spaceSm),
      child: Text(
        text.toUpperCase(),
        style: context.text.bodySmall?.copyWith(
            letterSpacing: 1.1, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final bool isDestructive;
  final bool showArrow;

  const _MenuTile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.onTap,
    this.isDestructive = false,
    this.showArrow = true,
  });

  @override
  Widget build(BuildContext context) {
    final color = isDestructive ? AppColors.error : null;

    return Container(
      margin: const EdgeInsets.only(bottom: AppConstants.spaceSm),
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(AppConstants.radiusMd),
        border: Border.all(color: context.borderColor),
      ),
      child: ListTile(
        onTap: onTap,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.radiusMd)),
        leading: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: (color ?? AppColors.primary).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(AppConstants.radiusSm),
          ),
          child: Icon(icon, size: 19, color: color ?? AppColors.primary),
        ),
        title: Text(title,
            style: context.text.titleMedium
                ?.copyWith(fontSize: 15, color: color)),
        subtitle: subtitle == null
            ? null
            : Text(subtitle!, style: context.text.bodySmall),
        trailing: showArrow
            ? const Icon(Icons.chevron_right_rounded, size: 22)
            : null,
      ),
    );
  }
}

class _ThemeTile extends StatelessWidget {
  const _ThemeTile();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeBloc, ThemeState>(
      builder: (context, state) {
        return Container(
          margin: const EdgeInsets.only(bottom: AppConstants.spaceSm),
          decoration: BoxDecoration(
            color: context.cardColor,
            borderRadius: BorderRadius.circular(AppConstants.radiusMd),
            border: Border.all(color: context.borderColor),
          ),
          child: SwitchListTile(
            value: state.isDark,
            activeThumbColor: AppColors.accent,
            onChanged: (_) =>
                context.read<ThemeBloc>().add(const ThemeToggled()),
            secondary: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppConstants.radiusSm),
              ),
              child: Icon(
                state.isDark
                    ? Icons.dark_mode_rounded
                    : Icons.light_mode_rounded,
                size: 19,
                color: AppColors.primary,
              ),
            ),
            title: Text('Dark Mode',
                style: context.text.titleMedium?.copyWith(fontSize: 15)),
            subtitle: Text(state.isDark ? 'On' : 'Off',
                style: context.text.bodySmall),
          ),
        );
      },
    );
  }
}