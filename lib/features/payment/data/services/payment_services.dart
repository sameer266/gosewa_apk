import 'dart:convert';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:gosewabooking/config/constants/api_config.dart';
import 'package:gosewabooking/core/error/api_error.dart';
import 'package:gosewabooking/features/payment/data/models/data_for_payment.dart';
import 'package:gosewabooking/features/payment/data/models/request_booking_model.dart';
import '../../../../core/network/client_info.dart';
import '../repository/payment_repository.dart';
import 'dart:developer' as developer;

class PaymentServices implements PaymentRepository {
  @override
  Future<Either<String, DataForPayment>> bookSeats(
      BookSeatRequestModel bookSeatRequest) async {
    try {
      final dio = await getDioWithToken();
      final response = await dio.post(
        ApiConfig.baseUrl + ApiConfig.bookSeats,
        data: bookSeatRequestModelToJson(bookSeatRequest),
      );

      developer.log('Book seats response: ${response.data}',
          name: 'PaymentServices');

      if (response.statusCode == 200) {
        final bookingData = response.data['data'];
        final bookingDataMain = dataForPaymentFromJson(jsonEncode(bookingData));
        return Right(bookingDataMain);
      } else {
        return Left(response.data['message'] ?? 'Booking failed');
      }
    } on DioException catch (e) {
      return Left(ApiErrorHandler.handleError(e));
    } catch (e) {
      return Left('An unexpected error occurred');
    }
  }

  /// Called by Flutter after Khalti SDK fires onPaymentResult with status=Completed.
  /// Sends booking_id + pidx + transaction_id + amount to Django.
  /// Django verifies with Khalti lookup and marks booking as 'booked'.
  @override
  Future<Either<String, bool>> onPaymentSuccess(
    String bookingId,
    num amount, // total price in rupees (e.g. 1500.0)
    String transactionId, {
    String pidx = '',
  }) async {
    try {
      final dio = await getDioWithToken();

      // Convert rupees → paisa for Khalti (1500 rupees = 150000 paisa)
      final amountInPaisa = (amount * 100).toInt();

      final body = {
        'booking_id': int.tryParse(bookingId) ?? bookingId,
        'pidx': pidx,
        'transaction_id': transactionId,
        'amount': amountInPaisa,
      };

      developer.log('[PaymentServices] Sending payment success: $body',
          name: 'PaymentServices');

      final response = await dio.post(
        ApiConfig.baseUrl + ApiConfig.onPaymentSuccess,
        data: body,
      );

      developer.log('[PaymentServices] Response: ${response.statusCode} - ${response.data}',
          name: 'PaymentServices');

      if (response.statusCode == 200 && response.data['success'] == true) {
        return const Right(true);
      } else {
        developer.log('[PaymentServices] Error: ${response.data}',
            name: 'PaymentServices');
        return Left(
          response.data['error'] ??
              response.data['message'] ??
              'Payment confirmation failed: ${response.data}',
        );
      }
    } on DioException catch (e) {
      developer.log('[PaymentServices] DioException: ${e.response?.statusCode} - ${e.response?.data}',
          name: 'PaymentServices');
      return Left(ApiErrorHandler.handleError(e));
    } catch (e) {
      developer.log('[PaymentServices] Error: $e', name: 'PaymentServices');
      return Left('An unexpected error occurred: $e');
    }
  }
}
