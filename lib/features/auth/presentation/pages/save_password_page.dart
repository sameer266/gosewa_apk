import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gosewabooking/config/constants/colors.dart';
import 'package:gosewabooking/core/constants/images.dart';
import 'package:gosewabooking/core/network/connection_checker.dart';
import 'package:gosewabooking/core/widgets/custom_toast.dart';
import 'package:gosewabooking/features/auth/domain/services/validate_input_data.dart';
import 'package:gosewabooking/features/auth/presentation/bloc/auth_bloc/auth_bloc.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';

class SavePasswordPage extends StatefulWidget {
  const SavePasswordPage({super.key});

  @override
  State<SavePasswordPage> createState() => _SavePasswordPageState();
}

class _SavePasswordPageState extends State<SavePasswordPage> {
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _onSave(BuildContext context, AuthState state) async {
    if (state is AuthLoading) return;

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

    final validation = validateSetPasswordData(
        _passwordController.text, _confirmController.text);

    if (!validation.success) {
      if (context.mounted) {
        CustomToast.show(
          context: context,
          type: ToastType.error,
          message: validation.message,
        );
      }
      return;
    }

    if (!context.mounted) return;
    if (state is ForgotPasswordSavePassword) {
      context.read<AuthBloc>().add(
          ForgotPassPasswordSetRequested(password: _passwordController.text));
    } else {
      context
          .read<AuthBloc>()
          .add(PasswordSetRequested(password: _passwordController.text));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is SignUpSuccess || state is ForgotPasswordSavePasswordSuccess) {
          CustomToast.show(
            context: context,
            type: ToastType.success,
            message: 'Password saved successfully!',
          );
          Navigator.pushNamedAndRemoveUntil(
              context, '/login', (r) => false);
        } else if (state is ForgotPasswordSavePasswordFailure) {
          CustomToast.show(
            context: context,
            type: ToastType.error,
            message: state.errorMessage,
          );
        } else if (state is SetPasswordFailure) {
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
            child: SingleChildScrollView(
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
                    'Set Password',
                    textAlign: TextAlign.center,
                    style: Theme.of(context)
                        .textTheme
                        .headlineMedium!
                        .copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Create a strong password for your account',
                    textAlign: TextAlign.center,
                    style: Theme.of(context)
                        .textTheme
                        .bodyLarge!
                        .copyWith(color: AppColor.lightColor),
                  ),
                  const SizedBox(height: 36),

                  // Password field
                  Text(
                    'Password',
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium!
                        .copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    textInputAction: TextInputAction.next,
                    obscureText: _obscurePassword,
                    controller: _passwordController,
                    decoration: InputDecoration(
                      hintText: 'Enter your password',
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                          color: AppColor.lightColor,
                        ),
                        onPressed: () =>
                            setState(() => _obscurePassword = !_obscurePassword),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Confirm password field
                  Text(
                    'Confirm Password',
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium!
                        .copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    textInputAction: TextInputAction.done,
                    obscureText: _obscureConfirm,
                    controller: _confirmController,
                    decoration: InputDecoration(
                      hintText: 'Confirm your password',
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscureConfirm
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                          color: AppColor.lightColor,
                        ),
                        onPressed: () =>
                            setState(() => _obscureConfirm = !_obscureConfirm),
                      ),
                    ),
                  ),
                  const SizedBox(height: 36),

                  // Save button
                  SizedBox(
                    height: 52,
                    child: ElevatedButton(
                      onPressed: () => _onSave(context, state),
                      child: state is AuthLoading
                          ? const SizedBox(
                              height: 22,
                              width: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: AppColor.whiteColor,
                              ),
                            )
                          : const Text('Save Password'),
                    ),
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
