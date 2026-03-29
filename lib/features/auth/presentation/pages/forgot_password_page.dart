import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gosewabooking/config/constants/colors.dart';
import 'package:gosewabooking/core/constants/images.dart';
import 'package:gosewabooking/core/network/connection_checker.dart';
import 'package:gosewabooking/core/widgets/custom_toast.dart';
import 'package:gosewabooking/features/auth/presentation/bloc/auth_bloc/auth_bloc.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final TextEditingController _emailController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _onSendOtp(BuildContext context, AuthState state) async {
    if (state is AuthLoading) return;

    final email = _emailController.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      CustomToast.show(context: context, type: ToastType.error, message: 'Please enter a valid email address');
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
      context.read<AuthBloc>().add(ForgotPassRequested(email: email));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is ForgotPasswordOTPVerification) {
          CustomToast.show(
            context: context,
            type: ToastType.success,
            message: 'OTP sent to your email',
          );
          Navigator.pushNamed(context, '/OTP', arguments: state.email);
        } else if (state is ForgotPasswordSavePasswordFailure) {
          CustomToast.show(context: context, type: ToastType.error, message: state.errorMessage);
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: AppColor.backgroundLight,
          appBar: AppBar(
            backgroundColor: AppColor.backgroundLight,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColor.darkColor, size: 20),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 24),
                  Center(child: SizedBox(height: 80, child: Image.asset(logoImage))),
                  const SizedBox(height: 32),
                  Text(
                    'Forgot Password?',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium!.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Enter your email and we\'ll send\nan OTP to reset your password',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyLarge!.copyWith(color: AppColor.lightColor, height: 1.5),
                  ),
                  const SizedBox(height: 36),
                  Text('Email Address', style: Theme.of(context).textTheme.bodyMedium!.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  TextField(
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.done,
                    controller: _emailController,
                    decoration: const InputDecoration(hintText: 'example@email.com'),
                  ),
                  const Spacer(),
                  SizedBox(
                    height: 52,
                    child: ElevatedButton(
                      onPressed: () => _onSendOtp(context, state),
                      child: state is AuthLoading
                          ? const SizedBox(
                              height: 22, width: 22,
                              child: CircularProgressIndicator(strokeWidth: 2.5, color: AppColor.whiteColor),
                            )
                          : const Text('Send OTP'),
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
