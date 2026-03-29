import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gosewabooking/config/constants/colors.dart';
import 'package:gosewabooking/core/constants/images.dart';
import 'package:gosewabooking/core/network/connection_checker.dart';
import 'package:gosewabooking/core/widgets/custom_toast.dart';
import 'package:gosewabooking/features/auth/domain/models/signup_request_model.dart';
import 'package:gosewabooking/features/auth/presentation/bloc/auth_bloc/auth_bloc.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _fullnameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();

  @override
  void dispose() {
    _phoneController.dispose();
    _fullnameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _onSignUp(BuildContext context, AuthState state) async {
    if (state is AuthLoading) return;

    final phone = _phoneController.text.trim();
    final fullName = _fullnameController.text.trim();
    final email = _emailController.text.trim();

    if (fullName.isEmpty) {
      CustomToast.show(context: context, type: ToastType.error, message: 'Please enter your full name');
      return;
    }
    if (email.isEmpty || !email.contains('@')) {
      CustomToast.show(context: context, type: ToastType.error, message: 'Please enter a valid email address');
      return;
    }
    if (phone.length != 10) {
      CustomToast.show(context: context, type: ToastType.error, message: 'Please enter a valid 10-digit phone number');
      return;
    }

    final isConnected = await ConnectionCheckerImpl(InternetConnection()).isConnected;
    if (!isConnected) {
      if (context.mounted) {
        CustomToast.show(context: context, type: ToastType.error, message: 'No internet connection. Please try again.');
      }
      return;
    }

    if (context.mounted) {
      context.read<AuthBloc>().add(SignUpRequested(
        signUpRequest: SignUpRequestModel(
          phone: phone,
          fullName: fullName,
          email: email,
        ),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is SignUpOtpVerification) {
          CustomToast.show(
            context: context,
            type: ToastType.success,
            message: 'OTP sent to your email',
          );
          Navigator.pushNamed(context, '/OTP', arguments: state.email);
        } else if (state is SignUpFailure) {
          CustomToast.show(context: context, type: ToastType.error, message: state.errorMessage);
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
                  Center(child: SizedBox(height: 90, child: Image.asset(logoImage))),
                  const SizedBox(height: 32),
                  Text(
                    'Create Account',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium!.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Sign up to get started with GoSewa',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyLarge!.copyWith(color: AppColor.lightColor),
                  ),
                  const SizedBox(height: 36),

                  // Full name
                  Text('Full Name', style: Theme.of(context).textTheme.bodyMedium!.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  TextField(
                    textInputAction: TextInputAction.next,
                    controller: _fullnameController,
                    decoration: const InputDecoration(hintText: 'Your full name'),
                  ),
                  const SizedBox(height: 16),

                  // Email
                  Text('Email Address', style: Theme.of(context).textTheme.bodyMedium!.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  TextField(
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    controller: _emailController,
                    decoration: const InputDecoration(hintText: 'example@email.com'),
                  ),
                  const SizedBox(height: 16),

                  // Phone
                  Text('Mobile Number', style: Theme.of(context).textTheme.bodyMedium!.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  TextField(
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.done,
                    controller: _phoneController,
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
                            SizedBox(width: 26, child: Image.asset(nepalPNG, fit: BoxFit.contain)),
                            const SizedBox(width: 6),
                            Text('+977', style: Theme.of(context).textTheme.bodyLarge!.copyWith(fontWeight: FontWeight.w600)),
                            const SizedBox(width: 10),
                            Container(height: 22, width: 1, color: AppColor.borderColor),
                            const SizedBox(width: 4),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 36),

                  SizedBox(
                    height: 52,
                    child: ElevatedButton(
                      onPressed: () => _onSignUp(context, state),
                      child: state is AuthLoading
                          ? const SizedBox(
                              height: 22, width: 22,
                              child: CircularProgressIndicator(strokeWidth: 2.5, color: AppColor.whiteColor),
                            )
                          : const Text('Sign Up'),
                    ),
                  ),
                  const SizedBox(height: 24),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('Already have an account? ', style: Theme.of(context).textTheme.bodyMedium),
                      GestureDetector(
                        onTap: () => Navigator.pushNamedAndRemoveUntil(context, '/login', (r) => false),
                        child: Text(
                          'Login',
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
