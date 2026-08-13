import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../Bloc/SearchBloc/search_bloc.dart';
import '../../../Bloc/SearchBloc/search_event.dart';
import '../../../Bloc/SearchBloc/search_state.dart';
import '../../../Config/AppColors/app_colors.dart';
import '../../../Config/AppConstants/app_constants.dart';
import '../../../Utils/Enums/enums.dart';
import '../../../Utils/Extensions/context_extension.dart';
import 'filter_sheet.dart';

class FilterBar extends StatelessWidget {
  const FilterBar({super.key});

  void _showSort(BuildContext context, SearchState state) {
    final bloc = context.read<SearchBloc>();
    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: AppConstants.spaceMd),
            Text('Sort By', style: context.text.titleLarge),
            const SizedBox(height: AppConstants.spaceSm),
            ...SortOption.values.map((option) => ListTile(
              title: Text(option.label),
              trailing: state.filter.sortBy == option
                  ? const Icon(Icons.check_circle_rounded,
                  color: AppColors.accent)
                  : null,
              onTap: () {
                bloc.add(SearchSortChanged(option));
                Navigator.pop(context);
              },
            )),
            const SizedBox(height: AppConstants.spaceMd),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SearchBloc, SearchState>(
      buildWhen: (p, c) => p.filter != c.filter || p.meta != c.meta,
      builder: (context, state) {
        final filter = state.filter;

        return SizedBox(
          height: 46,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(
                horizontal: AppConstants.spaceMd),
            children: [
              _Chip(
                label: 'Filters',
                icon: Icons.tune_rounded,
                badge: filter.activeCount,
                selected: filter.hasFilters,
                onTap: () => showFilterSheet(context),
              ),
              _Chip(
                label: filter.sortBy.label,
                icon: Icons.swap_vert_rounded,
                onTap: () => _showSort(context, state),
              ),
              _Chip(
                label: 'Direct',
                selected: filter.stops == 0,
                onTap: () => context.read<SearchBloc>().add(
                  SearchFilterApplied(
                    filter.stops == 0
                        ? filter.copyWith(clearStops: true)
                        : filter.copyWith(stops: 0),
                  ),
                ),
              ),
              ...DepartureSlot.values.map((slot) => _Chip(
                label: slot.label,
                icon: slot.icon,
                selected: filter.departureSlot == slot,
                onTap: () => context.read<SearchBloc>().add(
                  SearchFilterApplied(
                    filter.departureSlot == slot
                        ? filter.copyWith(clearSlot: true)
                        : filter.copyWith(departureSlot: slot),
                  ),
                ),
              )),
              if (filter.hasFilters)
                _Chip(
                  label: 'Clear',
                  icon: Icons.close_rounded,
                  isDestructive: true,
                  onTap: () => context
                      .read<SearchBloc>()
                      .add(const SearchFilterCleared()),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final IconData? icon;
  final bool selected;
  final int badge;
  final bool isDestructive;
  final VoidCallback onTap;

  const _Chip({
    required this.label,
    this.icon,
    this.selected = false,
    this.badge = 0,
    this.isDestructive = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final activeColor = isDestructive ? AppColors.error : AppColors.primary;
    final fg = selected
        ? Colors.white
        : (isDestructive ? AppColors.error : context.subText);

    return Padding(
      padding: const EdgeInsets.only(right: AppConstants.spaceSm),
      child: Material(
        color: selected ? activeColor : context.cardColor,
        borderRadius: BorderRadius.circular(AppConstants.radiusMd),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppConstants.radiusMd),
          child: Container(
            padding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            decoration: BoxDecoration(
              border: Border.all(
                  color: selected ? activeColor : context.borderColor),
              borderRadius: BorderRadius.circular(AppConstants.radiusMd),
            ),
            child: Row(
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 16, color: fg),
                  const SizedBox(width: 6),
                ],
                Text(
                  label,
                  style: context.text.bodyMedium?.copyWith(
                    color: fg,
                    fontWeight:
                    selected ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
                if (badge > 0) ...[
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 6, vertical: 1),
                    decoration: BoxDecoration(
                      color: selected ? Colors.white : AppColors.accent,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '$badge',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: selected ? activeColor : Colors.white,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}