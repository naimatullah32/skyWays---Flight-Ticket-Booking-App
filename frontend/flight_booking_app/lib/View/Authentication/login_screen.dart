import 'package:flutter/material.dart';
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

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _passwordFocus = FocusNode();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  void _submit(BuildContext context) {
    context.hideKeyboard();
    if (!_formKey.currentState!.validate()) return;

    context.read<AuthBloc>().add(
      AuthLoginRequested(
        email: _emailController.text,
        password: _passwordController.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocListener<AuthBloc, AuthState>(
        listenWhen: (p, c) =>
        c.action == AuthAction.login && p.status != c.status,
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
                  const SizedBox(height: AppConstants.spaceLg),

                  const AuthHeader(
                    title: 'Welcome Back',
                    subtitle:
                    'Sign in to continue booking your next journey with SkyWays.',
                  ),

                  const SizedBox(height: AppConstants.spaceXl),

                  // ---- Email ----
                  CustomTextField(
                    controller: _emailController,
                    label: 'Email Address',
                    hint: 'you@example.com',
                    prefixIcon: Icons.mail_outline_rounded,
                    keyboardType: TextInputType.emailAddress,
                    validator: Validators.email,
                    onSubmitted: (_) => _passwordFocus.requestFocus(),
                  ),

                  const SizedBox(height: AppConstants.spaceMd),

                  // ---- Password ----
                  BlocBuilder<AuthBloc, AuthState>(
                    buildWhen: (p, c) => p.obscurePassword != c.obscurePassword,
                    builder: (context, state) {
                      return CustomTextField(
                        controller: _passwordController,
                        focusNode: _passwordFocus,
                        label: 'Password',
                        hint: '••••••••',
                        prefixIcon: Icons.lock_outline_rounded,
                        obscureText: state.obscurePassword,
                        textInputAction: TextInputAction.done,
                        validator: (v) =>
                            Validators.required(v, 'Password'),
                        onSubmitted: (_) => _submit(context),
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

                  const SizedBox(height: AppConstants.spaceSm),

                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => Navigator.pushNamed(
                          context, RoutesName.forgotPassword),
                      child: const Text('Forgot Password?'),
                    ),
                  ),

                  const SizedBox(height: AppConstants.spaceMd),

                  // ---- Submit ----
                  BlocBuilder<AuthBloc, AuthState>(
                    buildWhen: (p, c) => p.status != c.status,
                    builder: (context, state) {
                      final loading = state.isLoading &&
                          state.action == AuthAction.login;
                      return GradientButton(
                        text: 'Sign In',
                        isLoading: loading,
                        onPressed: () => _submit(context),
                      );
                    },
                  ),

                  const SizedBox(height: AppConstants.spaceXl),

                  // ---- Register link ----
                  Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text("Don't have an account?",
                            style: context.text.bodyMedium),
                        TextButton(
                          onPressed: () => Navigator.pushNamed(
                              context, RoutesName.register),
                          child: const Text('Sign Up'),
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