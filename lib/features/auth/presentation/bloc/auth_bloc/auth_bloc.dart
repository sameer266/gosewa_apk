import 'package:dio/dio.dart' show Options;
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gosewabooking/config/constants/api_config.dart';
import 'package:gosewabooking/core/data/datasource/token_storage.dart';
import 'package:gosewabooking/core/network/client_info.dart';
import 'package:gosewabooking/features/auth/domain/models/login_request_model.dart';
import 'package:gosewabooking/features/auth/domain/models/signup_request_model.dart';
import 'package:gosewabooking/features/auth/domain/repository/auth_repository.dart';
import 'package:gosewabooking/features/auth/domain/services/auth_services.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository authRepository = AuthServices();
  AuthBloc() : super(AuthInitial()) {
    on<SignUpRequested>(_onSignUpRequested);
    on<OTPVerificationRequested>(_onOTPVerificationRequested);
    on<PasswordSetRequested>(_onPasswordSetRequested);
    on<LoginRequested>(_onLoginRequested);
    on<CheckUserRequested>(_onCheckUserRequested);
    on<LogOutRequested>(_onLogoutRequested);
    on<ForgotPassRequested>(_onForgotPassRequested);
    on<ForgotPassOTPVerificationRequested>(_onForgotPassOTPVerificationRequested);
    on<ForgotPassPasswordSetRequested>(_onForgotPassPasswordSetRequested);
  }

  Future<void> _onLoginRequested(
    LoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    final result = await authRepository.login(event.loginRequest);
    await result.fold(
      (failure) async => emit(LoginFailure(errorMessage: failure.message)),
      (data) async {
        await saveAccessToken(data['access'] as String);
        // refresh token is only returned on login, not on token refresh
        final newRefresh = data['refresh'] as String?;
        if (newRefresh != null && newRefresh.isNotEmpty) {
          await saveRefreshToken(newRefresh);
        }
        emit(LoginSuccess());
      },
    );
  }

  Future<void> _onSignUpRequested(
    SignUpRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    final result = await authRepository.signUp(event.signUpRequest);
    await result.fold(
      (failure) async => emit(SignUpFailure(errorMessage: failure.message)),
      (data) async => emit(SignUpOtpVerification(
        phone: data['phone'] as String,
        email: data['email'] as String? ?? '',
      )),
    );
  }

  Future<void> _onOTPVerificationRequested(
    OTPVerificationRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      final result =
          await authRepository.signUpOTPVerify(event.otpVerifyRequest);
      await result.fold(
        (failure) async => emit(OTPFailure(errorMessage: failure.message)),
        (data) async {
          await saveAccessToken(data['access'] as String);
          emit(SignUpSavePassword());
        },
      );
    } catch (e) {
      emit(OTPFailure(errorMessage: e.toString()));
    }
  }

  Future<void> _onPasswordSetRequested(
    PasswordSetRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    final result = await authRepository.setPassword(event.password);
    await result.fold(
      (failure) async =>
          emit(SetPasswordFailure(errorMessage: failure.message)),
      (data) async => emit(SignUpSuccess()),
    );
  }

  Future<void> _onCheckUserRequested(
    CheckUserRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    final result = await authRepository.checkLogin();
    await result.fold(
      (failure) async => emit(LoginFailure(errorMessage: failure)),
      (data) async {
        await saveAccessToken(data['access'] as String);
        // /api/token/refresh/ only returns a new access token, not a refresh token
        final newRefresh = data['refresh'] as String?;
        if (newRefresh != null && newRefresh.isNotEmpty) {
          await saveRefreshToken(newRefresh);
        }
        emit(LoginSuccess());
      },
    );
  }

  Future<void> _onLogoutRequested(
    LogOutRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      // Blacklist the refresh token server-side
      final String? refreshToken = await getRefreshToken();
      if (refreshToken != null && refreshToken.isNotEmpty) {
        try {
          final dio = getDio();
          final String? accessToken = await getAccessToken();
          await dio.post(
            ApiConfig.baseUrl + ApiConfig.logoutUrl,
            data: {'refresh': refreshToken},
            options: accessToken != null
                ? Options(headers: {'Authorization': 'Bearer $accessToken'})
                : null,
          );
        } catch (_) {
          // Server logout failure is non-fatal — still clear local tokens
        }
      }
      await deleteRefreshToken();
      await deleteAccessToken();
      await deleteUserRole();
      emit(AuthInitial());
    } catch (e) {
      await deleteRefreshToken();
      await deleteAccessToken();
      emit(AuthInitial());
    }
  }

  Future<void> _onForgotPassRequested(
    ForgotPassRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    final result = await authRepository.forgotPassword(event.email);
    await result.fold(
      (failure) async => emit(
          ForgotPasswordSavePasswordFailure(errorMessage: failure.message)),
      (data) async => emit(ForgotPasswordOTPVerification(
        phone: data['phone'] as String? ?? '',
        email: data['email'] as String? ?? event.email,
      )),
    );
  }

  Future<void> _onForgotPassOTPVerificationRequested(
    ForgotPassOTPVerificationRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      final result =
          await authRepository.signUpOTPVerify(event.otpVerifyRequest);
      await result.fold(
        (failure) async => emit(OTPFailure(errorMessage: failure.message)),
        (data) async {
          await saveAccessToken(data['access'] as String);
          emit(ForgotPasswordSavePassword());
        },
      );
    } catch (e) {
      emit(OTPFailure(errorMessage: e.toString()));
    }
  }

  Future<void> _onForgotPassPasswordSetRequested(
    ForgotPassPasswordSetRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    final result = await authRepository.resetPassword(event.password);
    await result.fold(
      (failure) async => emit(
          ForgotPasswordSavePasswordFailure(errorMessage: failure.message)),
      (data) async => emit(ForgotPasswordSavePasswordSuccess()),
    );
  }
}
