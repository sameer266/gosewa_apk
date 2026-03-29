import 'dart:convert';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:gosewabooking/config/constants/api_config.dart';
import 'package:gosewabooking/core/data/datasource/token_storage.dart';
import 'package:gosewabooking/core/error/api_error.dart';
import 'package:gosewabooking/features/vehicle_booking/domain/models/book_vehicle_model.dart';
import 'package:gosewabooking/features/vehicle_booking/domain/models/vehicle_details_model.dart';
import 'package:gosewabooking/features/vehicle_booking/domain/models/vehicle_reservations_model.dart';
import 'package:gosewabooking/features/vehicle_booking/domain/models/vehicle_type_model.dart';
import '../../../../core/network/client_info.dart';
import '../repository/vehicle_repository.dart';
import 'dart:developer' as developer;

class VehicleServices implements VehicleRepository {
  final Dio _dio = getDio();

  @override
  Future<Either<String, List<VehicleTypeModel>>> getVehicleTypes() async {
    try {
      //String accessToken = await getAccessToken() ?? '';
      final response = await _dio.get(
        ApiConfig.baseUrl + ApiConfig.getVehicleTypes,
        // options: Options(
        //   headers: {
        //     'Authorization': 'Bearer $accessToken',
        //   },
        // ),
      );
      developer.log('Vehicle', name: 'Get vehicle types', level: 1000);

      if (response.statusCode == 200) {
        final vehicleTypesData = response.data['data'];

        developer.log('Vehicle types found: $vehicleTypesData',
            name: 'Vehicle types ');

        final vehicleTypes =
            vehicleTypeListFromJson(jsonEncode(vehicleTypesData));

        return Right(vehicleTypes);
      } else {
        return Left(response.data['message'] ?? 'Getting vehicle types failed');
      }
    } on DioException catch (e) {
      return Left(ApiErrorHandler.handleError(e));
    } catch (e) {
      return Left('An unexpected error occurred');
    }
  }

  @override
  Future<Either<String, List<VehicleDetailsModel>>> getVehicleListViaSource(
      String source) async {
    try {
      //String accessToken = await getAccessToken() ?? '';

      final response = await _dio.get(
        "${ApiConfig.baseUrl}${ApiConfig.getVehicleListViaSource}source/?source=$source",
        // options: Options(
        //   headers: {
        //     'Authorization': 'Bearer $accessToken',
        //   },
        // ),
      );
      developer.log('Vehicle', name: 'Get vehicle List', level: 1000);

      if (response.statusCode == 200) {
        final vehicleListData = response.data['data'];

        developer.log('Vehicle list found: $vehicleListData',
            name: 'Vehicle list');
        final vehicleList =
            vehicleDetailsModelListFromJson(jsonEncode(vehicleListData));
        return Right(vehicleList);
      } else {
        return Left(response.data['message'] ?? 'Getting vehicle list failed');
      }
    } on DioException catch (e) {
      return Left(ApiErrorHandler.handleError(e));
    } catch (e) {
      return Left('An unexpected error occurred');
    }
  }

  @override
  Future<Either<String, List<VehicleDetailsModel>>> getVehicleList(
      int vehicleTypeId) async {
    try {
      //String accessToken = await getAccessToken() ?? '';

      final response = await _dio.get(
        ApiConfig.baseUrl + ApiConfig.getVehicleList + vehicleTypeId.toString() + "/",
        // options: Options(
        //   headers: {
        //     'Authorization': 'Bearer $accessToken',
        //   },
        // ),
      );
      developer.log('Vehicle', name: 'Get vehicle List', level: 1000);

      if (response.statusCode == 200) {
        final vehicleListData = response.data['data'];

        developer.log('Vehicle list found: $vehicleListData',
            name: 'Vehicle list');
        final vehicleList =
            vehicleDetailsModelListFromJson(jsonEncode(vehicleListData));
        return Right(vehicleList);
      } else {
        return Left(response.data['message'] ?? 'Getting vehicle list failed');
      }
    } on DioException catch (e) {
      return Left(ApiErrorHandler.handleError(e));
    } catch (e) {
      return Left('An unexpected error occurred');
    }
  }

  @override
  Future<Either<String, VehicleDetailsModel>> getVehicleDetail(int id) async {
    try {
      //String accessToken = await getAccessToken() ?? '';
      final response = await _dio.get(
        ApiConfig.baseUrl + ApiConfig.getVehicleDetail + id.toString() + "/",
        // options: Options(
        //   headers: {
        //     'Authorization': 'Bearer $accessToken',
        //   },
        // ),
      );
      developer.log('Vehicle', name: 'Get vehicle detail', level: 1000);

      if (response.statusCode == 200) {
        final vehicleData = response.data['data'];

        developer.log('Vehicle detail found: $vehicleData',
            name: 'Vehicle detail');

        final vehicle = vehicleDetailsModelFromJson(jsonEncode(vehicleData));

        return Right(vehicle);
      } else {
        return Left(
            response.data['message'] ?? 'Getting vehicle detail failed');
      }
    } on DioException catch (e) {
      return Left(ApiErrorHandler.handleError(e));
    } catch (e) {
      return Left('An unexpected error occurred');
    }
  }

  @override
  Future<Either<String, String>> reqBookVehicle(
      BookVehicleRequestModel bookRequest) async {
    try {
      String accessToken = await getAccessToken() ?? '';
      final response =
          await _dio.post(ApiConfig.baseUrl + ApiConfig.bookVehicle,
              options: Options(
                headers: {
                  'Authorization': 'Bearer $accessToken',
                },
              ),
              data: bookRequest.toJson());
      developer.log('Vehicle', name: 'book vehicle ', level: 1000);

      if (response.statusCode == 200) {
        final vehicleData = response.data['data'];

        developer.log('Vehicle booking: $vehicleData',
            name: 'booking Vehicle detail');

        return Right("Success");
      } else {
        return Left(response.data['message'] ?? 'Booking vehicle failed');
      }
    } on DioException catch (e) {
      return Left(ApiErrorHandler.handleError(e));
    } catch (e) {
      return Left('An unexpected error occurred');
    }
  }

  @override
  Future<Either<String, List<VehicleReservationModel>>>
      getVehicleReservations() async {
    try {
      String accessToken = await getAccessToken() ?? '';
      final response = await _dio.get(
        ApiConfig.baseUrl + ApiConfig.getVehicleReservations,
        options: Options(
          headers: {
            'Authorization': 'Bearer $accessToken',
          },
        ),
      );
      developer.log('Vehicle', name: 'booking vehicle list ', level: 1000);

      if (response.statusCode == 200) {
        final vehicleReservationData = response.data['data'];

        developer.log('Vehicle booking Reservation: $vehicleReservationData',
            name: 'booking Vehicle detail');

        return Right(vehicleReservationModelFromJson(
            jsonEncode(vehicleReservationData)));
      } else {
        return Left(response.data['message'] ?? 'Booking vehicle failed');
      }
    } on DioException catch (e) {
      return Left(ApiErrorHandler.handleError(e));
    } catch (e) {
      return Left('An unexpected error occurred');
    }
  }

  @override
  Future<Either<String, List<String>>> getVehicleLocations() async {
    try {
      final response = await _dio.get(
        ApiConfig.baseUrl + ApiConfig.getVehicleList + "null/",
      );
      developer.log('Vehicle', name: 'Get vehicle locations', level: 1000);

      if (response.statusCode == 200) {
        final vehicleListData = response.data['data'] as List<dynamic>;
        Set<String> uniqueSources = {};

        for (var item in vehicleListData) {
          if (item['source'] != null && item['source'].toString().trim().isNotEmpty) {
            uniqueSources.add(item['source'].toString().trim());
          }
        }

        return Right(uniqueSources.toList());
      } else {
        return Left(response.data['message'] ?? 'Getting vehicle locations failed');
      }
    } on DioException catch (e) {
      return Left(ApiErrorHandler.handleError(e));
    } catch (e) {
      return Left('An unexpected error occurred');
    }
  }
}
