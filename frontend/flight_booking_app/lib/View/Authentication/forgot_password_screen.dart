import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../Bloc/AuthBloc/auth_bloc.dart';
import '../../Bloc/AuthBloc/auth_event.dart';
import '../../Bloc/AuthBloc/auth_state.dart';
import '../../Config/AppColors/app_colors.dart';
import '../../Config/AppConstants/app_constants.dart';
import '../../Config/Components/auth_header.dart';
import '../../Config/Components/custom_button.dart';
import '../../Config/Components/custom_text_field.dart';
import '../../Utils/Enums/enums.dart';
import '../../Utils/Extensions/context_extension.dart';
import '../../Utils/Validators/validators.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailFormKey = GlobalKey<FormState>();
  final _resetFormKey = GlobalKey<FormState>();

  final _emailController = TextEditingController();
  final _otpController = TextEditingController();
  final _newPasswordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _otpController.dispose();
    _newPasswordController.dispose();
    super.dispose();
  }

  void _sendCode(BuildContext context) {
    context.hideKeyboard();
    if (!_emailFormKey.currentState!.validate()) return;
    context
        .read<AuthBloc>()
        .add(AuthForgotPasswordRequested(_emailController.text));
  }

  void _resetPassword(BuildContext context) {
    context.hideKeyboard();
    if (!_resetFormKey.currentState!.validate()) return;
    context.read<AuthBloc>().add(AuthResetPasswordRequested(
      email: _emailController.text,
      otp: _otpController.text,
      newPassword: _newPasswordController.text,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Reset Password')),
      body: BlocConsumer<AuthBloc, AuthState>(
        listenWhen: (p, c) =>
        (c.action == AuthAction.forgotPassword ||
            c.action == AuthAction.resetPassword) &&
            p.status != c.status,
        listener: (context, state) {
          if (state.status == Status.failure) {
            context.showSnack(state.message, isError: true);
          } else if (state.status == Status.success) {
            context.showSnack(state.message);
            if (state.action == AuthAction.resetPassword) {
              Navigator.pop(context);
            }
          }
        },
        builder: (context, state) {
          // Code bhej diya? → OTP step dikhao
          final codeSent = state.action == AuthAction.forgotPassword &&
              state.status == Status.success;

          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppConstants.spaceLg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AuthHeader(
                    title: codeSent ? 'Enter Reset Code' : 'Forgot Password?',
                    subtitle: codeSent
                        ? 'We sent a 6-digit code to ${_emailController.text.trim()}. Enter it below with your new password.'
                        : 'No worries. Enter your email and we will send you a reset code.',
                    icon: codeSent
                        ? Icons.mark_email_read_outlined
                        : Icons.lock_reset_rounded,
                  ),

                  const SizedBox(height: AppConstants.spaceXl),

                  if (!codeSent) ...[
                    Form(
                      key: _emailFormKey,
                      child: CustomTextField(
                        controller: _emailController,
                        label: 'Email Address',
                        hint: 'you@example.com',
                        prefixIcon: Icons.mail_outline_rounded,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.done,
                        validator: Validators.email,
                        onSubmitted: (_) => _sendCode(context),
                      ),
                    ),
                    const SizedBox(height: AppConstants.spaceXl),
                    GradientButton(
                      text: 'Send Reset Code',
                      isLoading: state.isLoading &&
                          state.action == AuthAction.forgotPassword,
                      onPressed: () => _sendCode(context),
                    ),
                  ] else ...[
                    Form(
                      key: _resetFormKey,
                      child: Column(
                        children: [
                          CustomTextField(
                            controller: _otpController,
                            label: 'Reset Code',
                            hint: '6-digit code',
                            prefixIcon: Icons.pin_outlined,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(6),
                            ],
                            validator: (v) => (v?.length ?? 0) == 6
                                ? null
                                : 'Enter the 6-digit code',
                          ),
                          const SizedBox(height: AppConstants.spaceMd),
                          CustomTextField(
                            controller: _newPasswordController,
                            label: 'New Password',
                            hint: 'At least 8 characters',
                            prefixIcon: Icons.lock_outline_rounded,
                            obscureText: true,
                            textInputAction: TextInputAction.done,
                            validator: Validators.password,
                            onSubmitted: (_) => _resetPassword(context),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppConstants.spaceXl),
                    GradientButton(
                      text: 'Reset Password',
                      isLoading: state.isLoading &&
                          state.action == AuthAction.resetPassword,
                      onPressed: () => _resetPassword(context),
                    ),
                    const SizedBox(height: AppConstants.spaceMd),
                    CustomButton(
                      text: 'Resend Code',
                      isOutlined: true,
                      onPressed: () => _sendCode(context),
                    ),
                  ],

                  const SizedBox(height: AppConstants.spaceLg),

                  // Dev helper — OTP terminal me print hota hai
                  Container(
                    padding: const EdgeInsets.all(AppConstants.spaceMd),
                    decoration: BoxDecoration(
                      color: AppColors.accentSoft,
                      borderRadius:
                      BorderRadius.circular(AppConstants.radiusMd),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.info_outline_rounded,
                            size: 18, color: AppColors.warning),
                        const SizedBox(width: AppConstants.spaceSm),
                        Expanded(
                          child: Text(
                            'Dev mode: the reset code is printed in your backend terminal.',
                            style: context.text.bodySmall?.copyWith(
                                color: AppColors.lightTextPrimary),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}