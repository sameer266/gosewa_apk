import 'dart:convert';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:gosewabooking/config/constants/api_config.dart';
import 'package:gosewabooking/core/data/datasource/token_storage.dart';
import 'package:gosewabooking/core/error/api_error.dart';
import 'package:gosewabooking/features/auth/domain/models/login_request_model.dart';
import 'package:gosewabooking/features/auth/domain/models/signup_request_model.dart';
import 'package:gosewabooking/features/auth/presentation/bloc/auth_bloc/auth_bloc.dart';
import 'package:gosewabooking/features/profile/data/models/user_profile.dart';
import '../../../../core/network/client_info.dart';
import '../repository/auth_repository.dart';
import 'dart:developer' as developer;

class AuthServices implements AuthRepository {
  final Dio _dio = getDio();

  @override
  Future<Either<String, Map<String, dynamic>>> checkLogin() async {
    try {
      String? refreshToken = await getRefreshToken();

      // No token stored — user has never logged in or has logged out
      if (refreshToken == null || refreshToken.isEmpty) {
        return Left('No refresh token found');
      }

      final response = await _dio.post(
        ApiConfig.baseUrl + ApiConfig.checkLogin,
        data: {"refresh": refreshToken},
        options: Options(receiveTimeout: const Duration(seconds: 10), sendTimeout: const Duration(seconds: 10)),
      );
      developer.log('Check Login', name: 'AuthProperty', level: 1000);

      if (response.statusCode == 200) {
        return Right(response.data);
      } else {
        return Left(response.data['message'] ?? 'Session expired');
      }
    } on DioException catch (e) {
      if (e.response != null) {
        return Left(
            e.response?.data['error'] ?? ApiErrorHandler.handleError(e));
      }
      return Left(ApiErrorHandler.handleError(e));
    } catch (e) {
      return Left('An unexpected error occurred');
    }
  }

  @override
  Future<Either<AuthFailure, Map<String, dynamic>>> login(
      LoginRequestModel loginRequest) async {
    try {
      final response = await _dio.post(
        ApiConfig.baseUrl + ApiConfig.loginUrl,
        data: loginRequest.toJson(),
        options: Options(receiveTimeout: const Duration(seconds: 15), sendTimeout: const Duration(seconds: 15)),
      );
      developer.log('Login', name: 'AuthProperty', level: 1000);

      if (response.statusCode == 200) {
        return Right(response.data);
      } else if (response.statusCode == 403) {
        return Left(AuthFailure(
            response.data['error'] ?? 'This account cannot log in to the mobile app.'));
      } else {
        return Left(AuthFailure(response.data['error'] ?? response.data['message'] ?? 'Login failed'));
      }
    } on DioException catch (e) {
      if (e.response != null) {
        final errMsg = e.response?.data['error'] ?? e.response?.data['message'];
        if (e.response?.statusCode == 403) {
          return Left(AuthFailure(
              errMsg ?? 'This account is not authorized to use the mobile app.'));
        }
        return Left(AuthFailure(errMsg ?? ApiErrorHandler.handleError(e)));
      }
      return Left(AuthFailure(ApiErrorHandler.handleError(e)));
    } catch (e) {
      return Left(AuthFailure(e.toString()));
    }
  }

  @override
  Future<Either<AuthFailure, Map<String, dynamic>>> signUp(
      SignUpRequestModel signUpRequest) async {
    try {
      final response = await _dio.post(
        ApiConfig.baseUrl + ApiConfig.signupUrl,
        data: signUpRequest.toJson(),
        options: Options(receiveTimeout: const Duration(seconds: 15), sendTimeout: const Duration(seconds: 15)),
      );
      developer.log('Sign up', name: 'AuthProperty', level: 1000);

      final signupData = response.data;

      developer.log('SignupData: $signupData', name: 'Auth Property');
      if (response.statusCode == 200) {
        return Right(response.data);
      } else {
        return Left(AuthFailure(response.data['message'] ?? 'Signup failed'));
      }
    } on DioException catch (e) {
      if (e.response != null) {
        return Left(AuthFailure(
            e.response?.data['error'] ?? ApiErrorHandler.handleError(e)));
      }

      return Left(AuthFailure(ApiErrorHandler.handleError(e)));
    } catch (e) {
      return Left(AuthFailure('An unexpected error occurred'));
    }
  }

  @override
  Future<Either<AuthFailure, Map<String, dynamic>>> signUpOTPVerify(
      OTPVerifyRequestModel otpVerifyRequest) async {
    try {
      final response = await _dio.post(
        ApiConfig.baseUrl + ApiConfig.verifyOTP,
        data: otpVerifyRequest.toJson(),
        options: Options(receiveTimeout: const Duration(seconds: 15), sendTimeout: const Duration(seconds: 15)),
      );
      developer.log('Verify OTP sign up', name: 'AuthProperty', level: 1000);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return Right(response.data);
      } else {
        return Left(
            AuthFailure(response.data['message'] ?? 'OTP verification failed'));
      }
    } on DioException catch (e) {
      if (e.response != null) {
        return Left(AuthFailure(
            e.response?.data['error'] ?? ApiErrorHandler.handleError(e)));
      }

      return Left(AuthFailure(ApiErrorHandler.handleError(e)));
    } catch (e) {
      return Left(AuthFailure('An unexpected error occurred'));
    }
  }

  @override
  Future<Either<AuthFailure, Map<String, dynamic>>> setPassword(
      String password) async {
    try {
      String accessToken = await getAccessToken() ?? '';
      final response = await _dio.post(
        ApiConfig.baseUrl + ApiConfig.setPassword,
        options: Options(
          headers: {
            'Authorization': 'Bearer $accessToken',
          },
        ),
        data: {"password": password},
      );
      developer.log('Set Password', name: 'AuthProperty', level: 1000);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return Right(response.data);
      } else {
        return Left(
            AuthFailure(response.data['message'] ?? 'Saving password failed!'));
      }
    } on DioException catch (e) {
      if (e.response != null) {
        return Left(AuthFailure(
            e.response?.data['error'] ?? ApiErrorHandler.handleError(e)));
      }

      return Left(AuthFailure(ApiErrorHandler.handleError(e)));
    } catch (e) {
      return Left(AuthFailure('An unexpected error occurred'));
    }
  }

  @override
  Future<Either<String, Profile>> getUserProfile() async {
    try {
      String accessToken = await getAccessToken() ?? '';
      final response = await _dio.get(
        ApiConfig.baseUrl + ApiConfig.onGetUserProfile,
        options: Options(
          headers: {
            'Authorization': 'Bearer $accessToken',
          },
        ),
      );
      developer.log('Get profile data', name: 'AuthProperty', level: 1000);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final profileData = response.data['data'];

        developer.log('profileData found: $profileData', name: 'profileData ');

        final profileDataFinal = profileFromJson(jsonEncode(profileData));

        return Right(profileDataFinal);
      } else {
        return Left(response.data['message'] ?? 'Get profile data failed!');
      }
    } on DioException catch (e) {
      if (e.response != null) {
        return Left(
            e.response?.data['error'] ?? ApiErrorHandler.handleError(e));
      }

      return Left(ApiErrorHandler.handleError(e));
    } catch (e) {
      return Left('An unexpected error occurred');
    }
  }

  @override
  Future<Either<String, DashboardStats>> getDashboardStats() async {
    try {
      String accessToken = await getAccessToken() ?? '';
      final response = await _dio.get(
        ApiConfig.baseUrl + ApiConfig.getUserDashboard,
        options: Options(
          headers: {'Authorization': 'Bearer $accessToken'},
        ),
      );
      if (response.statusCode == 200) {
        final stats = DashboardStats.fromJson(
          response.data['data'] as Map<String, dynamic>,
          recentBookingJson: response.data['recent_booking'] as List<dynamic>?,
        );
        return Right(stats);
      } else {
        return Left(response.data['message'] ?? 'Failed to load stats');
      }
    } on DioException catch (e) {
      return Left(ApiErrorHandler.handleError(e));
    } catch (e) {
      return Left('An unexpected error occurred');
    }
  }

  @override
  Future<Either<AuthFailure, Map<String, dynamic>>> forgotPassword(
      String email) async {
    try {
      final response = await _dio.post(
        ApiConfig.baseUrl + ApiConfig.onForgotPassword,
        data: {"email": email},
        options: Options(receiveTimeout: const Duration(seconds: 15), sendTimeout: const Duration(seconds: 15)),
      );
      developer.log('Forgot pass', name: 'AuthProperty', level: 1000);
      if (response.statusCode == 200) {
        return Right(response.data);
      } else {
        return Left(
            AuthFailure(response.data['message'] ?? 'Forgot pass failed'));
      }
    } on DioException catch (e) {
      if (e.response != null) {
        return Left(AuthFailure(
            e.response?.data['error'] ?? ApiErrorHandler.handleError(e)));
      }
      return Left(AuthFailure(ApiErrorHandler.handleError(e)));
    } catch (e) {
      return Left(AuthFailure('An unexpected error occurred'));
    }
  }

  @override
  Future<Either<AuthFailure, Map<String, dynamic>>> resetPassword(
      String password) async {
    try {
      String accessToken = await getAccessToken() ?? '';
      final response = await _dio.post(
        ApiConfig.baseUrl + ApiConfig.onResetPassword,
        options: Options(
          headers: {
            'Authorization': 'Bearer $accessToken',
          },
        ),
        data: {"password": password},
      );
      developer.log('ReSet Password', name: 'AuthProperty', level: 1000);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return Right(response.data);
      } else {
        return Left(AuthFailure(
            response.data['message'] ?? 'ReSaving password failed!'));
      }
    } on DioException catch (e) {
      if (e.response != null) {
        return Left(AuthFailure(
            e.response?.data['error'] ?? ApiErrorHandler.handleError(e)));
      }

      return Left(AuthFailure(ApiErrorHandler.handleError(e)));
    } catch (e) {
      return Left(AuthFailure('An unexpected error occurred'));
    }
  }
}
