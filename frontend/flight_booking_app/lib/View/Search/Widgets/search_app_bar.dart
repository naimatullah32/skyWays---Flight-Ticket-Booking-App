import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../Bloc/SearchBloc/search_bloc.dart';
import '../../../Bloc/SearchBloc/search_event.dart';
import '../../../Bloc/SearchBloc/search_state.dart';
import '../../../Config/AppColors/app_colors.dart';
import '../../../Config/AppConstants/app_constants.dart';
import '../../../Utils/Enums/enums.dart';
import '../../../Utils/Extensions/context_extension.dart';
import '../../../Utils/Extensions/date_extension.dart';

class SearchAppBar extends StatelessWidget {
  const SearchAppBar({super.key});

  Future<void> _pickDate(BuildContext context, SearchState state) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: state.query!.departureDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked == null || !context.mounted) return;
    context.read<SearchBloc>().add(SearchDateChanged(picked));
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SearchBloc, SearchState>(
      buildWhen: (p, c) => p.query != c.query || p.total != c.total,
      builder: (context, state) {
        final q = state.query;
        if (q == null) return const SizedBox.shrink();

        return Container(
          padding: EdgeInsets.only(
            top: context.padding.top + AppConstants.spaceSm,
            left: AppConstants.spaceMd,
            right: AppConstants.spaceMd,
            bottom: AppConstants.spaceMd,
          ),
          decoration: const BoxDecoration(
            gradient: AppColors.primaryGradient,
            borderRadius: BorderRadius.vertical(
                bottom: Radius.circular(AppConstants.radiusLg)),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back_rounded,
                        color: Colors.white),
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(q.from.code,
                                style: context.text.titleLarge
                                    ?.copyWith(color: Colors.white)),
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 8),
                              child: Icon(Icons.flight_rounded,
                                  size: 17, color: AppColors.accent),
                            ),
                            Text(q.to.code,
                                style: context.text.titleLarge
                                    ?.copyWith(color: Colors.white)),
                          ],
                        ),
                        Text(
                          '${q.passengers} ${q.passengers == 1 ? 'passenger' : 'passengers'} · ${q.cabinClass.label}',
                          style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.72),
                              fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => _pickDate(context, state),
                    icon: const Icon(Icons.edit_calendar_rounded,
                        color: Colors.white),
                  ),
                ],
              ),
              const SizedBox(height: AppConstants.spaceSm),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: AppConstants.spaceMd, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(AppConstants.radiusMd),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.calendar_today_rounded,
                        size: 14, color: Colors.white),
                    const SizedBox(width: 8),
                    Text(
                      q.departureDate.fullDate,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w500),
                    ),
                    if (state.total > 0) ...[
                      Text(' · ',
                          style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.5))),
                      Text(
                        '${state.total} flights',
                        style: const TextStyle(
                            color: AppColors.accent,
                            fontSize: 13,
                            fontWeight: FontWeight.w600),
                      ),
                    ],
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