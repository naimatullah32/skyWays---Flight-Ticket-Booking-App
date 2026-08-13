import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../Bloc/BookingBloc/booking_bloc.dart';
import '../../Bloc/BookingBloc/booking_event.dart';
import '../../Bloc/BookingBloc/booking_state.dart';
import '../../Config/AppColors/app_colors.dart';
import '../../Config/AppConstants/app_constants.dart';
import '../../Config/AppRoutes/routes_name.dart';
import '../../Config/Components/custom_button.dart';
import '../../Config/Components/custom_text_field.dart';
import '../../Models/passenger_model.dart';
import '../../Utils/Enums/enums.dart';
import '../../Utils/Extensions/context_extension.dart';
import '../../Utils/Extensions/string_extension.dart';
import '../../Utils/Validators/validators.dart';

class PassengerDetailsScreen extends StatelessWidget {
  final BookingBloc bloc;

  const PassengerDetailsScreen({super.key, required this.bloc});

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: bloc,
      child: const _PassengerView(),
    );
  }
}

class _PassengerView extends StatefulWidget {
  const _PassengerView();

  @override
  State<_PassengerView> createState() => _PassengerViewState();
}

class _PassengerViewState extends State<_PassengerView> {
  final _formKey = GlobalKey<FormState>();
  final _controllers = <int, Map<String, TextEditingController>>{};

  @override
  void initState() {
    super.initState();
    _initControllers();
  }

  void _initControllers() {
    final passengers = context.read<BookingBloc>().state.passengers;
    for (var i = 0; i < passengers.length; i++) {
      final p = passengers[i];
      _controllers[i] = {
        'name': TextEditingController(text: p.fullName),
        'email': TextEditingController(text: p.email),
        'phone': TextEditingController(text: p.phone),
        'passport': TextEditingController(text: p.passportNumber),
      };
    }
  }

  @override
  void dispose() {
    for (final map in _controllers.values) {
      for (final c in map.values) {
        c.dispose();
      }
    }
    super.dispose();
  }

  void _syncPassenger(int index) {
    final c = _controllers[index]!;
    context.read<BookingBloc>().add(
      BookingPassengerUpdated(
        index: index,
        passenger: PassengerModel(
          fullName: c['name']!.text,
          email: c['email']!.text,
          phone: c['phone']!.text,
          passportNumber: c['passport']!.text,
        ),
      ),
    );
  }

  void _submit() {
    context.hideKeyboard();
    if (!_formKey.currentState!.validate()) return;

    for (var i = 0; i < _controllers.length; i++) {
      _syncPassenger(i);
    }
    context.read<BookingBloc>().add(const BookingSubmitted());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Passenger Details')),
      body: BlocListener<BookingBloc, BookingState>(
        listenWhen: (p, c) => p.step != c.step || p.status != c.status,
        listener: (context, state) {
          if (state.step == BookingStep.confirmed && state.booking != null) {
            Navigator.pushReplacementNamed(
              context,
              RoutesName.bookingConfirmation,
              arguments: state.booking,
            );
          } else if (state.status == Status.failure) {
            context.showSnack(state.message, isError: true);
          }
        },
        child: BlocBuilder<BookingBloc, BookingState>(
          buildWhen: (p, c) => p.passengers.length != c.passengers.length,
          builder: (context, state) {
            return Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(AppConstants.spaceMd),
                children: [
                  _InfoBanner(count: state.passengers.length),
                  const SizedBox(height: AppConstants.spaceMd),

                  ...List.generate(
                    state.passengers.length,
                        (i) => _PassengerForm(
                      index: i,
                      controllers: _controllers[i]!,
                      onChanged: () => _syncPassenger(i),
                    ),
                  ),

                  const _SaveDetailsCheckbox(),
                  const SizedBox(height: 90),
                ],
              ),
            );
          },
        ),
      ),
      bottomNavigationBar: _BottomBar(onSubmit: _submit),
    );
  }
}

// ---------------- Widgets ----------------

class _InfoBanner extends StatelessWidget {
  final int count;
  const _InfoBanner({required this.count});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.spaceMd),
      decoration: BoxDecoration(
        color: AppColors.accentSoft,
        borderRadius: BorderRadius.circular(AppConstants.radiusMd),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline_rounded,
              size: 19, color: AppColors.warning),
          const SizedBox(width: AppConstants.spaceSm),
          Expanded(
            child: Text(
              'Enter details exactly as they appear on the passport or ID. $count ${count == 1 ? 'passenger' : 'passengers'} required.',
              style: context.text.bodySmall
                  ?.copyWith(color: AppColors.lightTextPrimary, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}

class _PassengerForm extends StatelessWidget {
  final int index;
  final Map<String, TextEditingController> controllers;
  final VoidCallback onChanged;

  const _PassengerForm({
    required this.index,
    required this.controllers,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppConstants.spaceMd),
      padding: const EdgeInsets.all(AppConstants.spaceMd),
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(AppConstants.radiusLg),
        border: Border.all(color: context.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: const BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  '${index + 1}',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(width: AppConstants.spaceSm),
              Text('Passenger ${index + 1}', style: context.text.titleMedium),
            ],
          ),
          const SizedBox(height: AppConstants.spaceMd),

          CustomTextField(
            controller: controllers['name']!,
            label: 'Full Name',
            hint: 'As on passport',
            prefixIcon: Icons.person_outline_rounded,
            keyboardType: TextInputType.name,
            validator: Validators.fullName,
            onChanged: (_) => onChanged(),
          ),
          const SizedBox(height: AppConstants.spaceMd),

          CustomTextField(
            controller: controllers['email']!,
            label: 'Email',
            hint: 'you@example.com',
            prefixIcon: Icons.mail_outline_rounded,
            keyboardType: TextInputType.emailAddress,
            validator: Validators.email,
            onChanged: (_) => onChanged(),
          ),
          const SizedBox(height: AppConstants.spaceMd),

          CustomTextField(
            controller: controllers['phone']!,
            label: 'Phone Number',
            hint: '03001234567',
            prefixIcon: Icons.phone_outlined,
            keyboardType: TextInputType.phone,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9+]')),
              LengthLimitingTextInputFormatter(15),
            ],
            validator: Validators.phone,
            onChanged: (_) => onChanged(),
          ),
          const SizedBox(height: AppConstants.spaceMd),

          CustomTextField(
            controller: controllers['passport']!,
            label: 'Passport / ID Number',
            hint: 'AB1234567',
            prefixIcon: Icons.badge_outlined,
            textInputAction: TextInputAction.done,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9]')),
              LengthLimitingTextInputFormatter(15),
              UpperCaseTextFormatter(),
            ],
            validator: Validators.passport,
            onChanged: (_) => onChanged(),
          ),
        ],
      ),
    );
  }
}

class UpperCaseTextFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    return TextEditingValue(
      text: newValue.text.toUpperCase(),
      selection: newValue.selection,
    );
  }
}

class _SaveDetailsCheckbox extends StatelessWidget {
  const _SaveDetailsCheckbox();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BookingBloc, BookingState>(
      buildWhen: (p, c) => p.saveDetails != c.saveDetails,
      builder: (context, state) {
        return CheckboxListTile(
          value: state.saveDetails,
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          activeColor: AppColors.primary,
          title: Text('Save my details for faster booking next time',
              style: context.text.bodyMedium),
          onChanged: (_) => context
              .read<BookingBloc>()
              .add(const BookingSaveDetailsToggled()),
        );
      },
    );
  }
}

class _BottomBar extends StatelessWidget {
  final VoidCallback onSubmit;
  const _BottomBar({required this.onSubmit});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BookingBloc, BookingState>(
      buildWhen: (p, c) => p.quote != c.quote || p.status != c.status,
      builder: (context, state) {
        return Container(
          padding: EdgeInsets.fromLTRB(
            AppConstants.spaceMd,
            AppConstants.spaceMd,
            AppConstants.spaceMd,
            AppConstants.spaceMd + context.padding.bottom,
          ),
          decoration: BoxDecoration(
            color: context.cardColor,
            border: Border(top: BorderSide(color: context.borderColor)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Total', style: context.text.bodySmall),
                    Text(
                      state.quote.totalPrice.toPrice,
                      style: context.text.titleLarge
                          ?.copyWith(color: AppColors.accent, fontSize: 22),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppConstants.spaceMd),
              Expanded(
                flex: 2,
                child: GradientButton(
                  text: 'Confirm Booking',
                  icon: Icons.check_circle_outline_rounded,
                  isLoading: state.isLoading,
                  onPressed: onSubmit,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}