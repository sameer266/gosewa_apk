import 'dart:convert';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:gosewabooking/config/constants/api_config.dart';
import 'package:gosewabooking/core/data/datasource/token_storage.dart';
import 'package:gosewabooking/core/error/api_error.dart';
import 'package:gosewabooking/features/bookings/data/models/booking_history.dart';
import '../../../../core/network/client_info.dart';
import '../repository/booking_history_repository.dart';
import 'dart:developer' as developer;

class BookingHistoryServices implements BookingHistoryRepository {
  final Dio _dio = getDio();

  @override
  Future<Either<String, List<BookingHistoryModel>>> getBookingHistroy() async {
    try {
      String accessToken = await getAccessToken() ?? '';

      final response = await _dio.get(
        ApiConfig.baseUrl + ApiConfig.getBookingHistory,
        options: Options(
          headers: {
            'Authorization': 'Bearer $accessToken',
          },
        ),
      );
      developer.log('Buses', name: 'Get All buses in Route', level: 1000);

      if (response.statusCode == 200) {
        final historyData = response.data["data"];

        developer.log('Booking History found ${jsonEncode(historyData)}',
            name: 'Booking History');

        final bookingHistory =
            bookingHistoryListFromJson(jsonEncode(historyData));

        return Right(bookingHistory);
      } else {
        return Left(
            response.data['message'] ?? 'Getting booking history failed');
      }
    } on DioException catch (e) {
      return Left(ApiErrorHandler.handleError(e));
    } catch (e) {
      return Left('An unexpected error occurred');
    }
  }
}
