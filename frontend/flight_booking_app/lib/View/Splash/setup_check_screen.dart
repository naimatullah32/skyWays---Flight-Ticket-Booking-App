import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../Bloc/ThemeBloc/theme_bloc.dart';
import '../../Bloc/ThemeBloc/theme_event.dart';
import '../../Bloc/ThemeBloc/theme_state.dart';
import '../../Config/AppColors/app_colors.dart';
import '../../Config/AppConstants/app_constants.dart';

class SetupCheckScreen extends StatelessWidget {
  const SetupCheckScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppConstants.appName),
        actions: [
          BlocBuilder<ThemeBloc, ThemeState>(
            builder: (context, state) => IconButton(
              icon: Icon(state.isDark ? Icons.light_mode : Icons.dark_mode),
              onPressed: () =>
                  context.read<ThemeBloc>().add(const ThemeToggled()),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppConstants.spaceLg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppConstants.spaceLg),
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius:
                BorderRadius.circular(AppConstants.radiusLg),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(AppConstants.appName,
                      style: text.headlineMedium
                          ?.copyWith(color: Colors.white)),
                  const SizedBox(height: AppConstants.spaceXs),
                  Text(AppConstants.appTagline,
                      style: text.bodyMedium
                          ?.copyWith(color: Colors.white70)),
                ],
              ),
            ),
            const SizedBox(height: AppConstants.spaceLg),
            const TextField(
              decoration: InputDecoration(
                hintText: 'Search flights',
                prefixIcon: Icon(Icons.search),
              ),
            ),
            const SizedBox(height: AppConstants.spaceMd),
            ElevatedButton(onPressed: () {}, child: const Text('Search')),
            const SizedBox(height: AppConstants.spaceMd),
            OutlinedButton(
                onPressed: () {}, child: const Text('Explore Destinations')),
            const Spacer(),
            Center(
              child: Text('Setup complete ✅',
                  style: text.bodyMedium),
            ),
          ],
        ),
      ),
    );
  }
}