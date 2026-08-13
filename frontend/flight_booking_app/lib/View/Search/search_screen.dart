import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../Config/AppRoutes/routes_name.dart';
import '../../Config/Widgets/empty_state.dart';
import '../../Config/Widgets/flight_card.dart';
import '../../Models/search_query_model.dart';
import '../../../Bloc/SearchBloc/search_bloc.dart';
import '../../../Bloc/SearchBloc/search_event.dart';
import '../../../Bloc/SearchBloc/search_state.dart';
import '../../../Config/AppColors/app_colors.dart';
import '../../../Config/AppConstants/app_constants.dart';
import '../../Repository/Flights/flight_repository.dart';
import '../../Utils/Enums/enums.dart';
import '../../Utils/Helpers/service_locator.dart';
import 'Widgets/filter_bar.dart';
import 'Widgets/flight_card_shimmer.dart';
import 'Widgets/search_app_bar.dart';




class SearchScreen extends StatelessWidget {
  final SearchQueryModel query;

  const SearchScreen({super.key, required this.query});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SearchBloc(repository: getIt<FlightRepository>())
        ..add(SearchStarted(query)),
      child: const _SearchView(),
    );
  }
}

class _SearchView extends StatefulWidget {
  const _SearchView();

  @override
  State<_SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends State<_SearchView> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  /// Neeche pahunchne se 300px pehle agla page mangwa lo
  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 300) {
      context.read<SearchBloc>().add(const SearchNextPageRequested());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          const SearchAppBar(),
          const SizedBox(height: AppConstants.spaceMd),
          const FilterBar(),
          const SizedBox(height: AppConstants.spaceSm),
          Expanded(
            child: BlocBuilder<SearchBloc, SearchState>(
              builder: (context, state) {
                return switch (state.status) {
                  Status.loading => const _LoadingList(),
                  Status.failure => _ErrorView(message: state.message),
                  Status.empty => const _EmptyView(),
                  _ => _ResultsList(
                    state: state,
                    controller: _scrollController,
                  ),
                };
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------- States ----------------

class _LoadingList extends StatelessWidget {
  const _LoadingList();

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: AppConstants.spaceMd),
      itemCount: 5,
      itemBuilder: (_, __) => const FlightCardShimmer(),
    );
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SearchBloc, SearchState>(
      builder: (context, state) {
        final hasFilters = state.filter.hasFilters;
        return EmptyState(
          icon: Icons.flight_takeoff_rounded,
          title: hasFilters ? 'No matching flights' : 'No flights found',
          message: hasFilters
              ? 'Try removing some filters to see more results.'
              : 'There are no flights on this route for the selected date. Try another date.',
          actionLabel: hasFilters ? 'Clear Filters' : null,
          onAction: hasFilters
              ? () => context
              .read<SearchBloc>()
              .add(const SearchFilterCleared())
              : null,
        );
      },
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  const _ErrorView({required this.message});

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      icon: Icons.cloud_off_rounded,
      title: 'Something went wrong',
      message: message,
      actionLabel: 'Try Again',
      onAction: () =>
          context.read<SearchBloc>().add(const SearchRefreshed()),
    );
  }
}

class _ResultsList extends StatelessWidget {
  final SearchState state;
  final ScrollController controller;

  const _ResultsList({required this.state, required this.controller});

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async {
        context.read<SearchBloc>().add(const SearchRefreshed());
        await context
            .read<SearchBloc>()
            .stream
            .firstWhere((s) => s.status != Status.loading);
      },
      child: ListView.builder(
        controller: controller,
        padding: const EdgeInsets.fromLTRB(
          AppConstants.spaceMd,
          0,
          AppConstants.spaceMd,
          AppConstants.spaceXl,
        ),
        itemCount: state.flights.length + (state.isLoadingMore ? 1 : 0),
        itemBuilder: (_, index) {
          if (index >= state.flights.length) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: AppConstants.spaceLg),
              child: Center(
                child: SizedBox(
                  width: 26,
                  height: 26,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.2,
                    valueColor: AlwaysStoppedAnimation(AppColors.accent),
                  ),
                ),
              ),
            );
          }

          final flight = state.flights[index];
          return FlightCard(
            flight: flight,
            onTap: () => Navigator.pushNamed(
              context,
              RoutesName.flightDetails,
              arguments: {
                'flight': flight,
                'query': state.query,
              },
            ),
          );
        },
      ),
    );
  }
}