import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../Bloc/ProfileBloc/profile_bloc.dart';
import '../../../Bloc/ProfileBloc/profile_event.dart';
import '../../../Bloc/ProfileBloc/profile_state.dart';
import '../../../Config/AppColors/app_colors.dart';
import '../../../Config/AppConstants/app_constants.dart';
import '../../../Config/Components/custom_button.dart';
import '../../../Config/Components/custom_text_field.dart';
import '../../../Utils/Enums/enums.dart';
import '../../../Utils/Extensions/context_extension.dart';
import '../../../Utils/Validators/validators.dart';

void showChangePasswordSheet(BuildContext context) {
  final bloc = context.read<ProfileBloc>();
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => BlocProvider.value(
      value: bloc,
      child: const _ChangePasswordSheet(),
    ),
  );
}

class _ChangePasswordSheet extends StatefulWidget {
  const _ChangePasswordSheet();

  @override
  State<_ChangePasswordSheet> createState() => _ChangePasswordSheetState();
}

class _ChangePasswordSheetState extends State<_ChangePasswordSheet> {
  final _formKey = GlobalKey<FormState>();
  final _currentController = TextEditingController();
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _submit() {
    context.hideKeyboard();
    if (!_formKey.currentState!.validate()) return;

    context.read<ProfileBloc>().add(ProfilePasswordChanged(
      currentPassword: _currentController.text,
      newPassword: _newController.text,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ProfileBloc, ProfileState>(
      listenWhen: (p, c) =>
      c.action == ProfileAction.changePassword &&
          c.status == Status.success,
      listener: (context, _) => Navigator.pop(context),
      child: Padding(
        padding:
        EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: Container(
          padding: EdgeInsets.fromLTRB(
            AppConstants.spaceMd,
            AppConstants.spaceMd,
            AppConstants.spaceMd,
            AppConstants.spaceLg + context.padding.bottom,
          ),
          decoration: BoxDecoration(
            color: context.isDark
                ? AppColors.darkSurface
                : AppColors.lightSurface,
            borderRadius: const BorderRadius.vertical(
                top: Radius.circular(AppConstants.radiusXl)),
          ),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: context.borderColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: AppConstants.spaceMd),
                Text('Change Password', style: context.text.titleLarge),
                const SizedBox(height: AppConstants.spaceLg),

                CustomTextField(
                  controller: _currentController,
                  label: 'Current Password',
                  prefixIcon: Icons.lock_outline_rounded,
                  obscureText: true,
                  validator: (v) =>
                      Validators.required(v, 'Current password'),
                ),
                const SizedBox(height: AppConstants.spaceMd),

                CustomTextField(
                  controller: _newController,
                  label: 'New Password',
                  hint: 'At least 8 characters',
                  prefixIcon: Icons.lock_reset_rounded,
                  obscureText: true,
                  validator: Validators.password,
                ),
                const SizedBox(height: AppConstants.spaceMd),

                CustomTextField(
                  controller: _confirmController,
                  label: 'Confirm New Password',
                  prefixIcon: Icons.check_circle_outline_rounded,
                  obscureText: true,
                  textInputAction: TextInputAction.done,
                  validator: (v) =>
                      Validators.confirmPassword(v, _newController.text),
                  onSubmitted: (_) => _submit(),
                ),
                const SizedBox(height: AppConstants.spaceLg),

                BlocBuilder<ProfileBloc, ProfileState>(
                  buildWhen: (p, c) => p.status != c.status,
                  builder: (context, state) {
                    return GradientButton(
                      text: 'Update Password',
                      isLoading: state.isLoading &&
                          state.action == ProfileAction.changePassword,
                      onPressed: _submit,
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}