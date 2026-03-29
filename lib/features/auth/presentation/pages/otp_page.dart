import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gosewabooking/config/constants/colors.dart';
import 'package:gosewabooking/core/constants/images.dart';
import 'package:gosewabooking/core/network/connection_checker.dart';
import 'package:gosewabooking/core/widgets/custom_toast.dart';
import 'package:gosewabooking/features/auth/domain/models/signup_request_model.dart';
import 'package:gosewabooking/features/auth/presentation/bloc/auth_bloc/auth_bloc.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:pinput/pinput.dart';

class OTPpage extends StatefulWidget {
  final String email;
  const OTPpage({super.key, required this.email});

  @override
  State<OTPpage> createState() => _OTPpageState();
}

class _OTPpageState extends State<OTPpage> {
  // Store otp in state — NOT as a global variable
  String _otp = '';

  Future<void> _onVerify(BuildContext context, AuthState state) async {
    if (state is AuthLoading) return;

    if (_otp.length != 6) {
      CustomToast.show(
        context: context,
        type: ToastType.error,
        message: 'Please enter the complete 6-digit OTP',
      );
      return;
    }

    final isConnected =
        await ConnectionCheckerImpl(InternetConnection()).isConnected;
    if (!isConnected) {
      if (context.mounted) {
        CustomToast.show(
          context: context,
          type: ToastType.error,
          message: 'No internet connection. Please try again.',
        );
      }
      return;
    }

    if (!context.mounted) return;
    final otpRequest =
        OTPVerifyRequestModel(phone: widget.email, otp: _otp);

    if (state is ForgotPasswordOTPVerification) {
      context.read<AuthBloc>().add(
          ForgotPassOTPVerificationRequested(otpVerifyRequest: otpRequest));
    } else {
      context
          .read<AuthBloc>()
          .add(OTPVerificationRequested(otpVerifyRequest: otpRequest));
    }
  }

  @override
  Widget build(BuildContext context) {
    final defaultPinTheme = PinTheme(
      width: 52,
      height: 52,
      textStyle: const TextStyle(
        fontSize: 20,
        color: AppColor.darkColor,
        fontWeight: FontWeight.w600,
      ),
      decoration: BoxDecoration(
        color: AppColor.whiteColor,
        border: Border.all(color: AppColor.borderColor, width: 1.5),
        borderRadius: BorderRadius.circular(10),
      ),
    );

    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is SignUpSavePassword) {
          CustomToast.show(
            context: context,
            type: ToastType.success,
            message: 'OTP verified! Please set your password.',
          );
          Navigator.pushNamedAndRemoveUntil(
              context, '/savePassword', (r) => false);
        } else if (state is ForgotPasswordSavePassword) {
          CustomToast.show(
            context: context,
            type: ToastType.success,
            message: 'OTP verified! Please set your new password.',
          );
          Navigator.pushNamedAndRemoveUntil(
              context, '/savePassword', (r) => false);
        } else if (state is OTPFailure) {
          CustomToast.show(
            context: context,
            type: ToastType.error,
            message: state.errorMessage,
          );
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: AppColor.backgroundLight,
          appBar: AppBar(
            backgroundColor: AppColor.backgroundLight,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded,
                  color: AppColor.darkColor, size: 20),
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

                  Center(
                    child: SizedBox(
                      height: 80,
                      child: Image.asset(logoImage),
                    ),
                  ),
                  const SizedBox(height: 32),

                  Text(
                    'Verify OTP',
                    textAlign: TextAlign.center,
                    style: Theme.of(context)
                        .textTheme
                        .headlineMedium!
                        .copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Enter the 6-digit code sent to\n${widget.email}',
                    textAlign: TextAlign.center,
                    style: Theme.of(context)
                        .textTheme
                        .bodyLarge!
                        .copyWith(color: AppColor.lightColor, height: 1.5),
                  ),
                  const SizedBox(height: 36),

                  // OTP input
                  Pinput(
                    length: 6,
                    defaultPinTheme: defaultPinTheme,
                    focusedPinTheme: defaultPinTheme.copyDecorationWith(
                      border:
                          Border.all(color: AppColor.primary, width: 2),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    submittedPinTheme: defaultPinTheme.copyDecorationWith(
                      border: Border.all(
                          color: AppColor.secondary, width: 1.5),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    pinputAutovalidateMode: PinputAutovalidateMode.onSubmit,
                    showCursor: true,
                    onChanged: (pin) => _otp = pin,
                    onCompleted: (pin) => _otp = pin,
                  ),
                  const Spacer(),

                  // Verify button
                  SizedBox(
                    height: 52,
                    child: ElevatedButton(
                      onPressed: () => _onVerify(context, state),
                      child: state is AuthLoading
                          ? const SizedBox(
                              height: 22,
                              width: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: AppColor.whiteColor,
                              ),
                            )
                          : const Text('Verify OTP'),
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
