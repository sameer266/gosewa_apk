import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gosewabooking/config/constants/colors.dart';
import 'package:gosewabooking/core/constants/images.dart';
import 'package:gosewabooking/core/network/connection_checker.dart';
import 'package:gosewabooking/core/widgets/custom_toast.dart';
import 'package:gosewabooking/features/auth/domain/models/login_request_model.dart';
import 'package:gosewabooking/features/auth/domain/services/validate_input_data.dart';
import 'package:gosewabooking/features/auth/presentation/bloc/auth_bloc/auth_bloc.dart';
import 'dart:developer' as developer;
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  bool obscurePassword = true;

  @override
  void dispose() {
    phoneController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> _onLogin(BuildContext context, AuthState state) async {
    if (state is AuthLoading) return;

    final isConnected =
        await ConnectionCheckerImpl(InternetConnection()).isConnected;

    if (!isConnected) {
      if (context.mounted) {
        CustomToast.show(
            context: context,
            type: ToastType.error,
            message: 'No internet connection. Please try again.');
      }
      return;
    }

    final validation =
        validateLoginData(phoneController.text, passwordController.text);
    developer.log('Login attempt — phone: ${phoneController.text}',
        name: 'LoginPage');

    if (validation.success) {
      if (context.mounted) {
        context.read<AuthBloc>().add(
              LoginRequested(
                loginRequest: LoginRequestModel(
                  phone: phoneController.text,
                  password: passwordController.text,
                ),
              ),
            );
      }
    } else {
      if (context.mounted) {
        CustomToast.show(
            context: context, type: ToastType.error, message: validation.message);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is LoginSuccess) {
          CustomToast.show(
              context: context,
              message: 'Login successful',
              type: ToastType.success);
          Navigator.pushNamedAndRemoveUntil(context, '/root', (r) => false);
        } else if (state is LoginFailure) {
          CustomToast.show(
              context: context,
              message: state.errorMessage,
              type: ToastType.error);
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: AppColor.backgroundLight,
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 60),

                  // Logo
                  Center(
                    child: SizedBox(
                      height: 90,
                      child: Image.asset(logoImage),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Title
                  Text(
                    'Welcome Back',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColor.darkColor,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Sign in to continue to GoSewa',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                          color: AppColor.lightColor,
                        ),
                  ),
                  const SizedBox(height: 36),

                  // Phone label
                  Text(
                    'Mobile Number',
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium!
                        .copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),

                  // Phone field
                  TextField(
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                    controller: phoneController,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(10),
                    ],
                    decoration: InputDecoration(
                      hintText: '98XXXXXXXX',
                      prefixIcon: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                                width: 26,
                                child: Image.asset(nepalPNG, fit: BoxFit.contain)),
                            const SizedBox(width: 6),
                            Text(
                              '+977',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyLarge!
                                  .copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: AppColor.darkColor),
                            ),
                            const SizedBox(width: 10),
                            Container(
                                height: 22, width: 1, color: AppColor.borderColor),
                            const SizedBox(width: 4),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Password label
                  Text(
                    'Password',
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium!
                        .copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),

                  // Password field
                  TextField(
                    textInputAction: TextInputAction.done,
                    obscureText: obscurePassword,
                    controller: passwordController,
                    decoration: InputDecoration(
                      hintText: 'Enter your password',
                      suffixIcon: IconButton(
                        icon: Icon(
                          obscurePassword
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                          color: AppColor.lightColor,
                        ),
                        onPressed: () =>
                            setState(() => obscurePassword = !obscurePassword),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Forgot password
                  Align(
                    alignment: Alignment.centerRight,
                    child: GestureDetector(
                      onTap: () =>
                          Navigator.pushNamed(context, '/forgotPassword'),
                      child: Text(
                        'Forgot password?',
                        style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                              color: AppColor.primary,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Login button
                  SizedBox(
                    height: 52,
                    child: ElevatedButton(
                      onPressed: () => _onLogin(context, state),
                      child: state is AuthLoading
                          ? const SizedBox(
                              height: 22,
                              width: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: AppColor.whiteColor,
                              ),
                            )
                          : const Text('Login'),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Sign up link
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "Don't have an account? ",
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      GestureDetector(
                        onTap: () => Navigator.pushNamedAndRemoveUntil(
                            context, '/signup', (r) => false),
                        child: Text(
                          'Sign up',
                          style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                                color: AppColor.primary,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
