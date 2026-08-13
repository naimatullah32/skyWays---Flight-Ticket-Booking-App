import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../Bloc/SearchBloc/search_bloc.dart';
import '../../../Bloc/SearchBloc/search_event.dart';
import '../../../Bloc/SearchBloc/search_state.dart';
import '../../../Config/AppColors/app_colors.dart';
import '../../../Config/AppConstants/app_constants.dart';
import '../../../Config/Components/custom_button.dart';
import '../../../Models/flight_filter_model.dart';
import '../../../Utils/Extensions/context_extension.dart';
import '../../../Utils/Extensions/date_extension.dart';
import '../../../Utils/Extensions/string_extension.dart';

void showFilterSheet(BuildContext context) {
  final bloc = context.read<SearchBloc>();

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => BlocProvider.value(
      value: bloc,
      child: const _FilterSheet(),
    ),
  );
}

class _FilterSheet extends StatefulWidget {
  const _FilterSheet();

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  /// Draft filter — Apply dabane tak Bloc ko nahi bhejte.
  /// ValueNotifier isliye taake setState na karna paRe.
  late final ValueNotifier<FlightFilterModel> _draft;

  @override
  void initState() {
    super.initState();
    _draft = ValueNotifier(context.read<SearchBloc>().state.filter);
  }

  @override
  void dispose() {
    _draft.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final meta = context.read<SearchBloc>().state.meta;

    return DraggableScrollableSheet(
      initialChildSize: 0.8,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color:
            context.isDark ? AppColors.darkSurface : AppColors.lightSurface,
            borderRadius: const BorderRadius.vertical(
                top: Radius.circular(AppConstants.radiusXl)),
          ),
          child: Column(
            children: [
              const SizedBox(height: AppConstants.spaceSm),
              Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: context.borderColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppConstants.spaceMd),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Filters', style: context.text.titleLarge),
                    TextButton(
                      onPressed: () => _draft.value = FlightFilterModel(
                          sortBy: _draft.value.sortBy),
                      child: const Text('Reset'),
                    ),
                  ],
                ),
              ),
              Divider(height: 1, color: context.borderColor),

              Expanded(
                child: ValueListenableBuilder<FlightFilterModel>(
                  valueListenable: _draft,
                  builder: (context, draft, _) {
                    return ListView(
                      controller: scrollController,
                      padding: const EdgeInsets.all(AppConstants.spaceMd),
                      children: [
                        // ---------- Price ----------
                        if (meta.maxPrice > meta.minPrice) ...[
                          _SectionTitle(
                            title: 'Price Range',
                            trailing:
                            '${(draft.minPrice ?? meta.minPrice).toPrice} - ${(draft.maxPrice ?? meta.maxPrice).toPrice}',
                          ),
                          RangeSlider(
                            min: meta.minPrice,
                            max: meta.maxPrice,
                            divisions: 20,
                            activeColor: AppColors.accent,
                            values: RangeValues(
                              draft.minPrice ?? meta.minPrice,
                              draft.maxPrice ?? meta.maxPrice,
                            ),
                            onChanged: (values) => _draft.value = draft.copyWith(
                              minPrice: values.start,
                              maxPrice: values.end,
                            ),
                          ),
                          const SizedBox(height: AppConstants.spaceMd),
                        ],

                        // ---------- Stops ----------
                        _SectionTitle(title: 'Stops'),
                        Wrap(
                          spacing: AppConstants.spaceSm,
                          children: [
                            _Option(
                              label: 'Any',
                              selected: draft.stops == null,
                              onTap: () => _draft.value =
                                  draft.copyWith(clearStops: true),
                            ),
                            _Option(
                              label: 'Direct only',
                              selected: draft.stops == 0,
                              onTap: () =>
                              _draft.value = draft.copyWith(stops: 0),
                            ),
                            if (meta.maxStops >= 1)
                              _Option(
                                label: '1+ Stop',
                                selected: draft.stops == 1,
                                onTap: () =>
                                _draft.value = draft.copyWith(stops: 1),
                              ),
                          ],
                        ),
                        const SizedBox(height: AppConstants.spaceLg),

                        // ---------- Duration ----------
                        if (meta.maxDuration > meta.minDuration) ...[
                          _SectionTitle(
                            title: 'Max Duration',
                            trailing: (draft.maxDuration ?? meta.maxDuration)
                                .toFlightDuration,
                          ),
                          Slider(
                            min: meta.minDuration.toDouble(),
                            max: meta.maxDuration.toDouble(),
                            divisions: 12,
                            activeColor: AppColors.accent,
                            value: (draft.maxDuration ?? meta.maxDuration)
                                .toDouble(),
                            onChanged: (v) => _draft.value =
                                draft.copyWith(maxDuration: v.round()),
                          ),
                          const SizedBox(height: AppConstants.spaceMd),
                        ],

                        // ---------- Airlines ----------
                        if (meta.airlines.isNotEmpty) ...[
                          _SectionTitle(title: 'Airlines'),
                          ...meta.airlines.map((airline) {
                            final checked =
                            draft.airlineCodes.contains(airline.code);
                            return CheckboxListTile(
                              value: checked,
                              contentPadding: EdgeInsets.zero,
                              controlAffinity:
                              ListTileControlAffinity.leading,
                              activeColor: AppColors.primary,
                              title: Text(airline.name,
                                  style: context.text.bodyLarge),
                              onChanged: (_) {
                                final codes =
                                Set<String>.from(draft.airlineCodes);
                                checked
                                    ? codes.remove(airline.code)
                                    : codes.add(airline.code);
                                _draft.value =
                                    draft.copyWith(airlineCodes: codes);
                              },
                            );
                          }),
                        ],

                        const SizedBox(height: AppConstants.spaceXl),
                      ],
                    );
                  },
                ),
              ),

              // ---------- Apply ----------
              Container(
                padding: EdgeInsets.fromLTRB(
                  AppConstants.spaceMd,
                  AppConstants.spaceMd,
                  AppConstants.spaceMd,
                  AppConstants.spaceMd + context.padding.bottom,
                ),
                decoration: BoxDecoration(
                  border:
                  Border(top: BorderSide(color: context.borderColor)),
                ),
                child: GradientButton(
                  text: 'Apply Filters',
                  onPressed: () {
                    context
                        .read<SearchBloc>()
                        .add(SearchFilterApplied(_draft.value));
                    Navigator.pop(context);
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final String? trailing;
  const _SectionTitle({required this.title, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppConstants.spaceSm),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: context.text.titleMedium),
          if (trailing != null)
            Text(trailing!,
                style: context.text.bodyMedium
                    ?.copyWith(color: AppColors.accent)),
        ],
      ),
    );
  }
}

class _Option extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _Option({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.transparent,
          border: Border.all(
              color: selected ? AppColors.primary : context.borderColor),
          borderRadius: BorderRadius.circular(AppConstants.radiusMd),
        ),
        child: Text(
          label,
          style: context.text.bodyMedium?.copyWith(
            color: selected ? Colors.white : null,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }
}