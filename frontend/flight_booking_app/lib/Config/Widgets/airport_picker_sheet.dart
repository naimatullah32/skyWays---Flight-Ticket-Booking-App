import 'package:flutter/material.dart';

import '../../../Config/AppColors/app_colors.dart';
import '../../../Config/AppConstants/app_constants.dart';
import '../../../Utils/Extensions/context_extension.dart';
import '../../Models/airport_model..dart';

/// Bottom sheet jo airport return karta hai (ya null agar cancel).
Future<AirportModel?> showAirportPicker(
    BuildContext context, {
      required List<AirportModel> airports,
      required String title,
      String? excludeCode,
    }) {
  return showModalBottomSheet<AirportModel>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _AirportPickerSheet(
      airports: airports.where((a) => a.code != excludeCode).toList(),
      title: title,
    ),
  );
}

class _AirportPickerSheet extends StatefulWidget {
  final List<AirportModel> airports;
  final String title;

  const _AirportPickerSheet({required this.airports, required this.title});

  @override
  State<_AirportPickerSheet> createState() => _AirportPickerSheetState();
}

class _AirportPickerSheetState extends State<_AirportPickerSheet> {
  final _controller = TextEditingController();
  final _query = ValueNotifier<String>('');

  @override
  void initState() {
    super.initState();
    _controller.addListener(() => _query.value = _controller.text);
  }

  @override
  void dispose() {
    _controller.dispose();
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.75,
      minChildSize: 0.5,
      maxChildSize: 0.92,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: context.isDark
                ? AppColors.darkSurface
                : AppColors.lightSurface,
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
                child: Column(
                  children: [
                    Text(widget.title, style: context.text.titleLarge),
                    const SizedBox(height: AppConstants.spaceMd),
                    TextField(
                      controller: _controller,
                      autofocus: true,
                      decoration: const InputDecoration(
                        hintText: 'Search city, airport or code',
                        prefixIcon: Icon(Icons.search_rounded, size: 20),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ValueListenableBuilder<String>(
                  valueListenable: _query,
                  builder: (context, query, _) {
                    final results = query.isEmpty
                        ? widget.airports
                        : widget.airports
                        .where((a) => a.matches(query))
                        .toList();

                    if (results.isEmpty) {
                      return Center(
                        child: Text('No airports found',
                            style: context.text.bodyMedium),
                      );
                    }

                    return ListView.separated(
                      controller: scrollController,
                      padding: const EdgeInsets.only(
                          bottom: AppConstants.spaceXl),
                      itemCount: results.length,
                      separatorBuilder: (_, __) =>
                          Divider(height: 1, color: context.borderColor),
                      itemBuilder: (_, index) {
                        final airport = results[index];
                        return ListTile(
                          onTap: () => Navigator.pop(context, airport),
                          leading: Container(
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(
                              color:
                              AppColors.primary.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(
                                  AppConstants.radiusSm),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              airport.code,
                              style: context.text.labelLarge?.copyWith(
                                  color: AppColors.primary, fontSize: 13),
                            ),
                          ),
                          title: Text(airport.city,
                              style: context.text.titleMedium),
                          subtitle: Text(
                            '${airport.airportName} · ${airport.country}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.text.bodySmall,
                          ),
                        );
                      },
                    );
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