import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../Bloc/HomeBloc/home_bloc.dart';
import '../../../Bloc/HomeBloc/home_event.dart';
import '../../../Bloc/HomeBloc/home_state.dart';
import '../../../Config/AppColors/app_colors.dart';
import '../../../Config/AppConstants/app_constants.dart';
import '../../../Config/Components/custom_button.dart';
import '../../../Utils/Enums/enums.dart';
import '../../../Utils/Extensions/context_extension.dart';
import '../../../Utils/Extensions/date_extension.dart';
import '../../Models/airport_model..dart';
import 'airport_picker_sheet.dart';

class FlightSearchCard extends StatelessWidget {
  const FlightSearchCard({super.key});

  Future<void> _pickAirport(
      BuildContext context, {
        required bool isFrom,
        required HomeState state,
      }) async {
    final airport = await showAirportPicker(
      context,
      airports: state.airports,
      title: isFrom ? 'Select Departure' : 'Select Destination',
      excludeCode: isFrom ? state.to.code : state.from.code,
    );
    if (airport == null || !context.mounted) return;

    context.read<HomeBloc>().add(
      isFrom
          ? HomeFromAirportChanged(airport)
          : HomeToAirportChanged(airport),
    );
  }

  Future<void> _pickDate(
      BuildContext context, {
        required bool isReturn,
        required HomeState state,
      }) async {
    final first = isReturn ? state.departureDate : DateTime.now();
    final initial = isReturn
        ? (state.returnDate ?? state.departureDate)
        : state.departureDate;

    final picked = await showDatePicker(
      context: context,
      initialDate: initial.isBefore(first) ? first : initial,
      firstDate: first,
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked == null || !context.mounted) return;

    context.read<HomeBloc>().add(
      isReturn
          ? HomeReturnDateChanged(picked)
          : HomeDepartureDateChanged(picked),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeBloc, HomeState>(
      builder: (context, state) {
        return Container(
          padding: const EdgeInsets.all(AppConstants.spaceMd),
          decoration: BoxDecoration(
            color: context.cardColor,
            borderRadius: BorderRadius.circular(AppConstants.radiusLg),
            border: Border.all(color: context.borderColor),
            boxShadow: context.isDark
                ? null
                : [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.07),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            children: [
              // ---------- Trip type ----------
              _TripTypeSelector(tripType: state.tripType),

              const SizedBox(height: AppConstants.spaceMd),

              // ---------- From / To ----------
              Stack(
                alignment: Alignment.centerRight,
                children: [
                  Column(
                    children: [
                      _AirportRow(
                        label: 'From',
                        airport: state.from,
                        icon: Icons.flight_takeoff_rounded,
                        onTap: () =>
                            _pickAirport(context, isFrom: true, state: state),
                      ),
                      Divider(
                          height: AppConstants.spaceLg,
                          color: context.borderColor),
                      _AirportRow(
                        label: 'To',
                        airport: state.to,
                        icon: Icons.flight_land_rounded,
                        onTap: () =>
                            _pickAirport(context, isFrom: false, state: state),
                      ),
                    ],
                  ),
                  // ---- Swap button ----
                  Material(
                    color: AppColors.primary,
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => context
                          .read<HomeBloc>()
                          .add(const HomeAirportsSwapped()),
                      child: const Padding(
                        padding: EdgeInsets.all(9),
                        child: Icon(Icons.swap_vert_rounded,
                            color: Colors.white, size: 20),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: AppConstants.spaceMd),

              // ---------- Dates ----------
              Row(
                children: [
                  Expanded(
                    child: _InfoTile(
                      label: 'Departure',
                      value: state.departureDate.dayMonth,
                      subValue: state.departureDate.weekdayName,
                      icon: Icons.calendar_today_rounded,
                      onTap: () =>
                          _pickDate(context, isReturn: false, state: state),
                    ),
                  ),
                  const SizedBox(width: AppConstants.spaceSm),
                  Expanded(
                    child: _InfoTile(
                      label: 'Return',
                      value: state.isRoundTrip
                          ? (state.returnDate?.dayMonth ?? 'Select')
                          : '—',
                      subValue: state.isRoundTrip
                          ? (state.returnDate?.weekdayName ?? 'Optional')
                          : 'One way',
                      icon: Icons.event_repeat_rounded,
                      enabled: state.isRoundTrip,
                      onTap: state.isRoundTrip
                          ? () =>
                          _pickDate(context, isReturn: true, state: state)
                          : null,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: AppConstants.spaceSm),

              // ---------- Passengers / Cabin ----------
              Row(
                children: [
                  Expanded(
                    child: _InfoTile(
                      label: 'Passengers',
                      value: '${state.passengers}',
                      subValue:
                      state.passengers == 1 ? 'Adult' : 'Adults',
                      icon: Icons.person_outline_rounded,
                      onTap: () => _showPassengerSheet(context, state),
                    ),
                  ),
                  const SizedBox(width: AppConstants.spaceSm),
                  Expanded(
                    child: _InfoTile(
                      label: 'Class',
                      value: state.cabinClass.label.split(' ').first,
                      subValue: 'Cabin',
                      icon: Icons.airline_seat_recline_normal_rounded,
                      onTap: () => _showCabinSheet(context, state),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: AppConstants.spaceLg),

              GradientButton(
                text: 'Search Flights',
                icon: Icons.search_rounded,
                onPressed: state.canSearch
                    ? () => context
                    .read<HomeBloc>()
                    .add(const HomeSearchSubmitted())
                    : null,
              ),
            ],
          ),
        );
      },
    );
  }

  void _showPassengerSheet(BuildContext context, HomeState state) {
    final bloc = context.read<HomeBloc>();
    showModalBottomSheet(
      context: context,
      builder: (_) => _OptionSheet(
        title: 'Passengers',
        children: List.generate(9, (i) {
          final count = i + 1;
          return ListTile(
            title: Text('$count ${count == 1 ? 'Passenger' : 'Passengers'}'),
            trailing: state.passengers == count
                ? const Icon(Icons.check_circle_rounded,
                color: AppColors.accent)
                : null,
            onTap: () {
              bloc.add(HomePassengersChanged(count));
              Navigator.pop(context);
            },
          );
        }),
      ),
    );
  }

  void _showCabinSheet(BuildContext context, HomeState state) {
    final bloc = context.read<HomeBloc>();
    showModalBottomSheet(
      context: context,
      builder: (_) => _OptionSheet(
        title: 'Cabin Class',
        children: CabinClass.values.map((c) {
          return ListTile(
            title: Text(c.label),
            trailing: state.cabinClass == c
                ? const Icon(Icons.check_circle_rounded,
                color: AppColors.accent)
                : null,
            onTap: () {
              bloc.add(HomeCabinClassChanged(c));
              Navigator.pop(context);
            },
          );
        }).toList(),
      ),
    );
  }
}

// ---------------- Sub widgets ----------------

class _TripTypeSelector extends StatelessWidget {
  final TripType tripType;
  const _TripTypeSelector({required this.tripType});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: context.isDark ? AppColors.darkField : AppColors.lightField,
        borderRadius: BorderRadius.circular(AppConstants.radiusMd),
      ),
      child: Row(
        children: TripType.values.map((type) {
          final selected = tripType == type;
          return Expanded(
            child: GestureDetector(
              onTap: () =>
                  context.read<HomeBloc>().add(HomeTripTypeChanged(type)),
              child: AnimatedContainer(
                duration: AppConstants.shortAnim,
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: selected ? AppColors.primary : Colors.transparent,
                  borderRadius: BorderRadius.circular(AppConstants.radiusSm),
                ),
                child: Text(
                  type.label,
                  textAlign: TextAlign.center,
                  style: context.text.bodyMedium?.copyWith(
                    color: selected ? Colors.white : context.subText,
                    fontWeight:
                    selected ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _AirportRow extends StatelessWidget {
  final String label;
  final AirportModel airport;
  final IconData icon;
  final VoidCallback onTap;

  const _AirportRow({
    required this.label,
    required this.airport,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppConstants.radiusSm),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Icon(icon, size: 22, color: AppColors.accent),
            const SizedBox(width: AppConstants.spaceMd),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: context.text.bodySmall),
                  const SizedBox(height: 2),
                  Text(
                    airport.isEmpty ? 'Select airport' : airport.city,
                    style: context.text.titleLarge?.copyWith(fontSize: 19),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    airport.isEmpty
                        ? '—'
                        : '${airport.code} · ${airport.airportName}',
                    style: context.text.bodySmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 48), // swap button ki jagah
          ],
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final String label;
  final String value;
  final String subValue;
  final IconData icon;
  final VoidCallback? onTap;
  final bool enabled;

  const _InfoTile({
    required this.label,
    required this.value,
    required this.subValue,
    required this.icon,
    this.onTap,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: enabled ? 1 : 0.5,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppConstants.radiusMd),
        child: Container(
          padding: const EdgeInsets.all(AppConstants.spaceMd),
          decoration: BoxDecoration(
            color: context.isDark ? AppColors.darkField : AppColors.lightField,
            borderRadius: BorderRadius.circular(AppConstants.radiusMd),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, size: 15, color: context.subText),
                  const SizedBox(width: 6),
                  Text(label, style: context.text.bodySmall),
                ],
              ),
              const SizedBox(height: 6),
              Text(value,
                  style: context.text.titleMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis),
              Text(subValue,
                  style: context.text.bodySmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
      ),
    );
  }
}

class _OptionSheet extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const _OptionSheet({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: AppConstants.spaceMd),
          Text(title, style: context.text.titleLarge),
          const SizedBox(height: AppConstants.spaceSm),
          Flexible(child: ListView(shrinkWrap: true, children: children)),
          const SizedBox(height: AppConstants.spaceMd),
        ],
      ),
    );
  }
}