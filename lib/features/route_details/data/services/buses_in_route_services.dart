import 'dart:convert';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:gosewabooking/config/constants/api_config.dart';
import 'package:gosewabooking/core/data/model/response/search_model.dart';
import 'package:gosewabooking/core/error/api_error.dart';
import 'package:gosewabooking/features/route_details/data/models/route_bus_model.dart';
import '../../../../core/network/client_info.dart';
import '../repository/buses_in_route_repository.dart';
import 'dart:developer' as developer;

class BusesInRouteServices implements BusesInRouteRepository {
  final Dio _dio = getDio();

  @override
  Future<Either<String, RouteBusModel>> getAllBusesInRoute(
      SearchBusesModel searchRouteModel) async {
    DateTime date = searchRouteModel.departureDate ?? DateTime.now();
    try {
      // String accessToken = await getAccessToken() ?? '';
      Map<String, dynamic> queryParams = {
        "source": searchRouteModel.source,
        "destination": searchRouteModel.destination,
        "departure_time": "${date.year}-${date.month}-${date.day}"
        // "departure_time":"2025-03-09"
      };
      final response = await _dio.get(
        ApiConfig.baseUrl + ApiConfig.getBusesInRoute,
        queryParameters: queryParams,
        // options: Options(
        //   headers: {
        //     'Authorization': 'Bearer $accessToken',
        //   },
        // ),
      );
      developer.log('Buses', name: 'Get All buses in Route', level: 1000);

      if (response.statusCode == 200) {
        final routesData = response.data;

        developer.log('Bueses in Route found: ${jsonEncode(routesData)}',
            name: 'Routes ');

        final allRoutes = routeBusModelFromJson(jsonEncode(routesData));

        return Right(allRoutes);
      } else {
        return Left(response.data['message'] ?? 'Getting all buses failed');
      }
    } on DioException catch (e) {
      if (e.response != null) {
        return Left(
            e.response?.data['error'] ?? ApiErrorHandler.handleError(e));
      }
      return Left(ApiErrorHandler.handleError(e));
    } catch (e, st) {
      developer.log('Error parsing buses in route response: $e',
          name: 'BusesInRouteServices', error: e, stackTrace: st);
      return Left('An unexpected error occurred');
    }
  }

  @override
  Future<Either<String, RouteBusModel>> getAllBusesInRouteViaId(
      String routeId) async {
    try {
      // String accessToken = await getAccessToken() ?? '';
      final response = await _dio.get(
        ApiConfig.baseUrl + ApiConfig.getBusesInRouteViaRouteId + routeId + "/",
        // options: Options(
        //   headers: {
        //     'Authorization': 'Bearer $accessToken',
        //   },
        // ),
      );
      developer.log('Buses', name: 'Get All buses in Route', level: 1000);

      if (response.statusCode == 200) {
        final routesData = response.data['data'];

        developer.log('Bueses in Route found: ${jsonEncode(routesData)}',
            name: 'Routes ');

        final allRoutes = routeBusModelFromJson(jsonEncode(routesData));

        return Right(allRoutes);
      } else {
        return Left(response.data['message'] ?? 'Getting all buses failed');
      }
    } on DioException catch (e) {
      if (e.response != null) {
        return Left(
            e.response?.data['error'] ?? ApiErrorHandler.handleError(e));
      }
      return Left(ApiErrorHandler.handleError(e));
    } catch (e, st) {
      developer.log('Error parsing buses in route (viaId) response: $e',
          name: 'BusesInRouteServices', error: e, stackTrace: st);
      return Left('An unexpected error occurred');
    }
  }
}
