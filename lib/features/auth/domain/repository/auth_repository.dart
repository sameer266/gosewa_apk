import 'package:dartz/dartz.dart';
import 'package:gosewabooking/features/auth/domain/models/login_request_model.dart';
import 'package:gosewabooking/features/auth/domain/models/signup_request_model.dart';
import 'package:gosewabooking/features/auth/presentation/bloc/auth_bloc/auth_bloc.dart';
import 'package:gosewabooking/features/profile/data/models/user_profile.dart';

abstract class AuthRepository {
  Future<Either<AuthFailure, Map<String, dynamic>>> login(
    LoginRequestModel loginRequest,
  );

  Future<Either<AuthFailure, Map<String, dynamic>>> signUp(
      SignUpRequestModel signUpRequest);

  Future<Either<AuthFailure, Map<String, dynamic>>> signUpOTPVerify(
      OTPVerifyRequestModel otpVerifyRequest);

  Future<Either<AuthFailure, Map<String, dynamic>>> setPassword(
      String password);

  Future<Either<String, Map<String, dynamic>>> checkLogin();

  Future<Either<String, Profile>> getUserProfile();

  Future<Either<String, DashboardStats>> getDashboardStats();

  Future<Either<AuthFailure, Map<String, dynamic>>> forgotPassword(
      String email);
  Future<Either<AuthFailure, Map<String, dynamic>>> resetPassword(
      String password);
}
