import 'dart:convert';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:gosewabooking/config/constants/api_config.dart';
import 'package:gosewabooking/core/error/api_error.dart';
import 'package:gosewabooking/features/bus/data/models/bus_seats.dart';
import '../../../../core/network/client_info.dart';
import '../repository/bus_seats.dart';
import 'dart:developer' as developer;

class BusSeatsDetailsServices implements BusSeatsDetailsRepository {
  // Use authenticated Dio so the token is always sent
  late final Future<Dio> _dioFuture = getDioWithToken();

  @override
  Future<Either<String, BusSeatsDetailsModel>> getBusSeatsDetails(
      String busId) async {
    try {
      final dio = await _dioFuture;
      final response = await dio.get(
        '${ApiConfig.baseUrl}${ApiConfig.getBusSeatDetails}$busId/',
      );
      developer.log('Bus Seats', name: 'Get bus seat details', level: 1000);

      if (response.statusCode == 200) {
        final busSeatsDetails = response.data;
        developer.log('Bus Seats details: ${jsonEncode(busSeatsDetails)}',
            name: 'Bus Seats');
        return Right(busSeatsDetailsFromJson(jsonEncode(busSeatsDetails)));
      } else {
        return Left(response.data['message'] ?? 'Getting bus seat details failed');
      }
    } on DioException catch (e) {
      return Left(ApiErrorHandler.handleError(e));
    } catch (e) {
      return Left('An unexpected error occurred');
    }
  }
}
