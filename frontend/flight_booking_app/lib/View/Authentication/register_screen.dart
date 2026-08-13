import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../Bloc/AuthBloc/auth_bloc.dart';
import '../../Bloc/AuthBloc/auth_event.dart';
import '../../Bloc/AuthBloc/auth_state.dart';
import '../../Config/AppConstants/app_constants.dart';
import '../../Config/AppRoutes/routes_name.dart';
import '../../Config/Components/auth_header.dart';
import '../../Config/Components/custom_button.dart';
import '../../Config/Components/custom_text_field.dart';
import '../../Utils/Enums/enums.dart';
import '../../Utils/Extensions/context_extension.dart';
import '../../Utils/Validators/validators.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _submit(BuildContext context) {
    context.hideKeyboard();
    if (!_formKey.currentState!.validate()) return;

    context.read<AuthBloc>().add(
      AuthRegisterRequested(
        name: _nameController.text,
        email: _emailController.text,
        phone: _phoneController.text,
        password: _passwordController.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create Account')),
      body: BlocListener<AuthBloc, AuthState>(
        listenWhen: (p, c) =>
        c.action == AuthAction.register && p.status != c.status,
        listener: (context, state) {
          if (state.status == Status.success) {
            context.showSnack(state.message);
            Navigator.pushNamedAndRemoveUntil(
              context,
              RoutesName.home,
                  (_) => false,
            );
          } else if (state.status == Status.failure) {
            context.showSnack(state.message, isError: true);
          }
        },
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppConstants.spaceLg),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const AuthHeader(
                    title: 'Join SkyWays',
                    subtitle:
                    'Create your account and start exploring flights worldwide.',
                    icon: Icons.person_add_alt_1_rounded,
                  ),

                  const SizedBox(height: AppConstants.spaceXl),

                  CustomTextField(
                    controller: _nameController,
                    label: 'Full Name',
                    hint: 'Ahmed Raza',
                    prefixIcon: Icons.person_outline_rounded,
                    keyboardType: TextInputType.name,
                    textCapitalizationFix: TextCapitalization.words,
                    validator: Validators.fullName,
                  ),
                  const SizedBox(height: AppConstants.spaceMd),

                  CustomTextField(
                    controller: _emailController,
                    label: 'Email Address',
                    hint: 'you@example.com',
                    prefixIcon: Icons.mail_outline_rounded,
                    keyboardType: TextInputType.emailAddress,
                    validator: Validators.email,
                  ),
                  const SizedBox(height: AppConstants.spaceMd),

                  CustomTextField(
                    controller: _phoneController,
                    label: 'Phone Number',
                    hint: '03001234567',
                    prefixIcon: Icons.phone_outlined,
                    keyboardType: TextInputType.phone,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9+]')),
                      LengthLimitingTextInputFormatter(15),
                    ],
                    validator: Validators.phone,
                  ),
                  const SizedBox(height: AppConstants.spaceMd),

                  // ---- Password ----
                  BlocBuilder<AuthBloc, AuthState>(
                    buildWhen: (p, c) => p.obscurePassword != c.obscurePassword,
                    builder: (context, state) {
                      return CustomTextField(
                        controller: _passwordController,
                        label: 'Password',
                        hint: 'At least 8 characters',
                        prefixIcon: Icons.lock_outline_rounded,
                        obscureText: state.obscurePassword,
                        validator: Validators.password,
                        suffix: IconButton(
                          icon: Icon(
                            state.obscurePassword
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            size: 20,
                            color: context.subText,
                          ),
                          onPressed: () => context
                              .read<AuthBloc>()
                              .add(const AuthPasswordVisibilityToggled()),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: AppConstants.spaceMd),

                  // ---- Confirm Password ----
                  BlocBuilder<AuthBloc, AuthState>(
                    buildWhen: (p, c) =>
                    p.obscureConfirmPassword != c.obscureConfirmPassword,
                    builder: (context, state) {
                      return CustomTextField(
                        controller: _confirmController,
                        label: 'Confirm Password',
                        hint: 'Re-enter your password',
                        prefixIcon: Icons.lock_reset_rounded,
                        obscureText: state.obscureConfirmPassword,
                        textInputAction: TextInputAction.done,
                        validator: (v) => Validators.confirmPassword(
                            v, _passwordController.text),
                        onSubmitted: (_) => _submit(context),
                        suffix: IconButton(
                          icon: Icon(
                            state.obscureConfirmPassword
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            size: 20,
                            color: context.subText,
                          ),
                          onPressed: () => context.read<AuthBloc>().add(
                            const AuthPasswordVisibilityToggled(
                                isConfirmField: true),
                          ),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: AppConstants.spaceXl),

                  BlocBuilder<AuthBloc, AuthState>(
                    buildWhen: (p, c) => p.status != c.status,
                    builder: (context, state) {
                      final loading = state.isLoading &&
                          state.action == AuthAction.register;
                      return GradientButton(
                        text: 'Create Account',
                        isLoading: loading,
                        onPressed: () => _submit(context),
                      );
                    },
                  ),

                  const SizedBox(height: AppConstants.spaceLg),

                  Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('Already have an account?',
                            style: context.text.bodyMedium),
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Sign In'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}