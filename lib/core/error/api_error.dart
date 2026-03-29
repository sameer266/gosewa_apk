import 'package:dio/dio.dart';
import 'package:gosewabooking/core/constants/navigator_key.dart';

class ApiErrorHandler {
  static String handleError(DioException error) {
    String errorMessage = 'An unexpected error occurred';

    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout) {
      _navigateTo('/noconnection');
      errorMessage = 'Connection timeout. Please try again.';
    } else if (error.type == DioExceptionType.unknown) {
      _navigateTo('/noconnection');
      errorMessage = 'No internet connection. Please check your connection.';
    } else if (error.type == DioExceptionType.cancel) {
      _navigateTo('/noconnection');
      errorMessage = 'Request was cancelled.';
    } else if (error.type == DioExceptionType.badResponse &&
        error.response != null) {
      final data = error.response?.data;
      final statusCode = error.response!.statusCode ?? 0;

      if (data is Map<String, dynamic> && data.containsKey('message')) {
        errorMessage = data['message'];
      } else if (statusCode == 401) {
        errorMessage = 'Unauthorized. Please log in again.';
        _navigateTo('/login');
      } else if (statusCode >= 400 && statusCode < 500) {
        errorMessage = 'The requested resource was not found.';
        _navigateTo('/noresource');
      } else if (statusCode >= 500) {
        errorMessage = 'Service is under maintenance.';
        _navigateTo('/undermaintenance');
      } else {
        errorMessage = 'An error occurred: $statusCode';
        _navigateTo('/noconnection');
      }
    }

    return errorMessage;
  }

  static void _navigateTo(String route) {
    navigatorKey.currentState?.pushNamed(route);
  }
}
