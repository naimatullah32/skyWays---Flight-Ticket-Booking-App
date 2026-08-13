import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../Bloc/HomeBloc/home_bloc.dart';
import '../../Bloc/HomeBloc/home_event.dart';
import '../../Bloc/HomeBloc/home_state.dart';
import '../../Config/AppConstants/app_constants.dart';
import '../../Config/AppRoutes/routes_name.dart';
import '../../Config/Widgets/destination_card.dart';
import '../../Config/Widgets/flight_card.dart';
import '../../Config/Widgets/flight_search_card.dart';
import '../../Config/Widgets/home_header.dart';
import '../../Config/Widgets/shimmer_box.dart';
import '../../Models/search_query_model.dart';
import '../../Repository/Home/home_repository.dart';
import '../../Utils/Enums/enums.dart';
import '../../Utils/Extensions/context_extension.dart';
import '../../Utils/Extensions/date_extension.dart';
import '../../Utils/Helpers/service_locator.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => HomeBloc(repository: getIt<HomeRepository>())
        ..add(const HomeDataRequested()),
      child: const _HomeView(),
    );
  }
}

class _HomeView extends StatelessWidget {
  const _HomeView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocListener<HomeBloc, HomeState>(
        listenWhen: (p, c) => p.navigateToSearch != c.navigateToSearch,
        listener: (context, state) {
          final query = state.navigateToSearch;
          if (query == null) return;

          context.read<HomeBloc>().add(const HomeNavigationHandled());
          Navigator.pushNamed(context, RoutesName.search, arguments: query);
        },
        child: SafeArea(
          child: RefreshIndicator(
            onRefresh: () async {
              context.read<HomeBloc>().add(const HomeRefreshed());
              await context
                  .read<HomeBloc>()
                  .stream
                  .firstWhere((s) => s.status != Status.loading);
            },
            child: ListView(
              padding: const EdgeInsets.symmetric(
                  vertical: AppConstants.spaceMd),
              children: [
                Padding(
                  padding:
                  const EdgeInsets.symmetric(horizontal: AppConstants.spaceMd),
                  child: HomeHeader(),
                ),
                const SizedBox(height: AppConstants.spaceLg),
                const Padding(
                  padding:
                  EdgeInsets.symmetric(horizontal: AppConstants.spaceMd),
                  child: FlightSearchCard(),
                ),
                const SizedBox(height: AppConstants.spaceLg),
                const _RecentSearchesSection(),
                const _PopularSection(),
                const _RecommendedSection(),
                const SizedBox(height: AppConstants.spaceXl),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------- Sections ----------------

class _SectionHeader extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _SectionHeader({required this.title, this.actionLabel, this.onAction});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
          AppConstants.spaceMd, 0, AppConstants.spaceMd, AppConstants.spaceMd),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: context.text.titleLarge?.copyWith(fontSize: 18)),
          if (actionLabel != null)
            TextButton(onPressed: onAction, child: Text(actionLabel!)),
        ],
      ),
    );
  }
}

class _RecentSearchesSection extends StatelessWidget {
  const _RecentSearchesSection();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeBloc, HomeState>(
      buildWhen: (p, c) => p.recentSearches != c.recentSearches,
      builder: (context, state) {
        if (state.recentSearches.isEmpty) return const SizedBox.shrink();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _SectionHeader(
              title: 'Recent Searches',
              actionLabel: 'Clear',
              onAction: () => context
                  .read<HomeBloc>()
                  .add(const HomeRecentSearchesCleared()),
            ),
            SizedBox(
              height: 74,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                    horizontal: AppConstants.spaceMd),
                itemCount: state.recentSearches.length,
                itemBuilder: (_, index) => _RecentChip(
                  query: state.recentSearches[index],
                  onTap: () => context
                      .read<HomeBloc>()
                      .add(HomeRecentSearchSelected(index)),
                ),
              ),
            ),
            const SizedBox(height: AppConstants.spaceLg),
          ],
        );
      },
    );
  }
}

class _RecentChip extends StatelessWidget {
  final SearchQueryModel query;
  final VoidCallback onTap;

  const _RecentChip({required this.query, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: AppConstants.spaceSm),
        padding: const EdgeInsets.symmetric(
            horizontal: AppConstants.spaceMd, vertical: 10),
        decoration: BoxDecoration(
          color: context.cardColor,
          borderRadius: BorderRadius.circular(AppConstants.radiusMd),
          border: Border.all(color: context.borderColor),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text('${query.from.code} ',
                    style: context.text.titleMedium?.copyWith(fontSize: 15)),
                const Icon(Icons.arrow_forward_rounded, size: 14),
                Text(' ${query.to.code}',
                    style: context.text.titleMedium?.copyWith(fontSize: 15)),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              '${query.departureDate.dayMonth} · ${query.passengers} pax',
              style: context.text.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _PopularSection extends StatelessWidget {
  const _PopularSection();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeBloc, HomeState>(
      buildWhen: (p, c) =>
      p.destinations != c.destinations || p.status != c.status,
      builder: (context, state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _SectionHeader(title: 'Popular Destinations'),
            SizedBox(
              height: 176,
              child: state.isLoading && state.destinations.isEmpty
                  ? ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                    horizontal: AppConstants.spaceMd),
                itemCount: 3,
                itemBuilder: (_, __) => Padding(
                  padding: const EdgeInsets.only(right: AppConstants.spaceMd),
                  child: ShimmerBox(
                      width: 168,
                      height: 176,
                      radius: AppConstants.radiusLg),
                ),
              )
                  : ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                    horizontal: AppConstants.spaceMd),
                itemCount: state.destinations.length,
                itemBuilder: (_, index) {
                  final d = state.destinations[index];
                  return DestinationCard(
                    destination: d,
                    onTap: () {
                      final airport = state.airports.firstWhere(
                            (a) => a.code == d.code,
                        orElse: () => state.to,
                      );
                      context
                          .read<HomeBloc>()
                          .add(HomeToAirportChanged(airport));
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: AppConstants.spaceLg),
          ],
        );
      },
    );
  }
}

class _RecommendedSection extends StatelessWidget {
  const _RecommendedSection();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeBloc, HomeState>(
      buildWhen: (p, c) =>
      p.recommended != c.recommended || p.status != c.status,
      builder: (context, state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _SectionHeader(title: 'Best Deals This Week'),
            SizedBox(
              height: 250,
              child: state.isLoading && state.recommended.isEmpty
                  ? ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                    horizontal: AppConstants.spaceMd),
                itemCount: 2,
                itemBuilder: (_, __) =>  Padding(
                  padding: EdgeInsets.only(right: AppConstants.spaceMd),
                  child: ShimmerBox(
                      width: 280,
                      height: 218,
                      radius: AppConstants.radiusLg),
                ),
              )
                  : ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                    horizontal: AppConstants.spaceMd),
                itemCount: state.recommended.length,
                itemBuilder: (_, index) => FlightCard(
                  flight: state.recommended[index],
                  compact: true,
                  onTap: () => Navigator.pushNamed(
                    context,
                    RoutesName.flightDetails,
                    arguments: state.recommended[index],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}