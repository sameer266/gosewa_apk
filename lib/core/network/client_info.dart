import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:gosewabooking/config/constants/api_config.dart';
import 'package:gosewabooking/core/constants/navigator_key.dart';
import '../data/datasource/token_storage.dart';

Future<Dio> getDioWithToken() async {
  final Dio dio = getDio();

  dio.interceptors.add(InterceptorsWrapper(
    onRequest: (RequestOptions options, RequestInterceptorHandler handler) async {
      final String? accessToken = await getAccessToken();
      if (accessToken != null) {
        options.headers['Authorization'] = 'Bearer $accessToken';
      }
      handler.next(options);
    },
    onError: (DioException error, ErrorInterceptorHandler handler) async {
      if (error.response?.statusCode == 401) {
        final bool refreshed = await _refreshAccessToken();
        if (refreshed) {
          final String? newToken = await getAccessToken();
          if (newToken != null) {
            final options = error.requestOptions;
            options.headers['Authorization'] = 'Bearer $newToken';
            try {
              final retryResponse = await dio.request(
                options.path,
                options: Options(
                    method: options.method, headers: options.headers),
                data: options.data,
                queryParameters: options.queryParameters,
              );
              return handler.resolve(retryResponse);
            } catch (_) {
              // retry itself failed — fall through to _handleLogout
            }
          }
        }
        _handleLogout();
      }
      handler.next(error);
    },
  ));

  return dio;
}

Dio getDio() {
  final Dio dio = Dio(BaseOptions(
    connectTimeout: const Duration(seconds: 12),
    receiveTimeout: const Duration(seconds: 12),
  ));

  dio.options.headers[HttpHeaders.acceptEncodingHeader] = '*';
  dio.options.headers['Content-Type'] = 'application/json';
  dio.options.headers['Accept'] = 'application/json';

  // Only log in debug mode — remove in release
  assert(() {
    dio.interceptors.add(LogInterceptor(responseBody: true, requestBody: true));
    return true;
  }());

  return dio;
}

/// Attempts to refresh the access token using the stored refresh token.
/// Returns true on success, false on any failure.
Future<bool> _refreshAccessToken() async {
  try {
    final String? refreshToken = await getRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) {
      debugPrint('No refresh token stored.');
      return false;
    }

    // Use a fresh Dio instance to avoid interceptor recursion
    final Dio dio = getDio();
    final response = await dio.post(
      ApiConfig.baseUrl + ApiConfig.tokenRefresh, // FIX: was just baseUrl
      data: {'refresh': refreshToken},
    );

    if (response.statusCode == 200) {
      final String? newAccess = response.data['access'];
      final String? newRefresh = response.data['refresh']; // save rotated refresh token
      if (newAccess != null) {
        await saveAccessToken(newAccess);
        if (newRefresh != null) await saveRefreshToken(newRefresh);
        return true;
      }
    }
    debugPrint('Token refresh returned ${response.statusCode}');
    return false;
  } catch (e) {
    debugPrint('Token refresh error: $e');
    return false;
  }
}

/// Clears all stored tokens and redirects to login.
void _handleLogout() {
  clearTokens().then((_) {
    debugPrint('Session expired — tokens cleared. Redirecting to login.');
    // Navigate to login and clear the entire navigation stack
    navigatorKey.currentState
        ?.pushNamedAndRemoveUntil('/login', (route) => false);
  });
}

Future<void> clearTokens() async {
  await deleteAccessToken();
  await deleteRefreshToken();
}
