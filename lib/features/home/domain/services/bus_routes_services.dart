import 'dart:convert';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:gosewabooking/config/constants/api_config.dart';
import 'package:gosewabooking/core/data/datasource/token_storage.dart';
import 'package:gosewabooking/core/error/api_error.dart';
import 'package:gosewabooking/features/home/domain/models/bus_routes.dart';
import '../../../../core/network/client_info.dart';
import '../repository/bus_routes_repository.dart';
import 'dart:developer' as developer;

class SearchBusesServices implements SearchBusesRepository {
  final Dio _dio = getDio();

  @override
  Future<Either<String, List<AllRoutesModel>>> getAllRoutes() async {
    try {
      String accessToken = await getAccessToken() ?? '';
      final response = await _dio.get(
        ApiConfig.baseUrl + ApiConfig.allRoutes,
        options: Options(
          headers: {
            'Authorization': 'Bearer $accessToken',
          },
        ),
      );
      developer.log('Routes', name: 'Get All ROutes', level: 1000);

      if (response.statusCode == 200) {
        final routesData = response.data['data'];

        developer.log('Routes found: $routesData', name: 'Routes ');

        final allRoutes = allRoutesModelFromJson(jsonEncode(routesData));

        return Right(allRoutes);
      } else {
        return Left(response.data['message'] ?? 'Getting all routes failed');
      }
    } on DioException catch (e) {
      if (e.response != null) {
        return Left(
            e.response?.data['error'] ?? ApiErrorHandler.handleError(e));
      }
      return Left(ApiErrorHandler.handleError(e));
    } catch (e, st) {
      developer.log('Error in getAllRoutes: $e', name: 'SearchBusesServices', error: e, stackTrace: st);
      return Left('An unexpected error occurred');
    }
  }

  @override
  Future<Either<String, List<PopularRoutesModel>>> getPopularRoutes() async {
    try {
      // Popular routes is a public endpoint — no auth token needed
      final response = await _dio.get(
        ApiConfig.baseUrl + ApiConfig.popularRoutes,
      );
      developer.log('popular routes', name: 'Get Popular Routes', level: 1000);

      if (response.statusCode == 200) {
        final routesData = response.data['data'];

        developer.log('Popular Routes found: $routesData',
            name: 'Popular Routes ');

        final popularRoutes =
            popularRoutesModelFromJson(jsonEncode(routesData));

        return Right(popularRoutes);
      } else {
        return Left(
            response.data['message'] ?? 'Getting popular routes failed');
      }
    } on DioException catch (e) {
      return Left(ApiErrorHandler.handleError(e));
    } catch (e, st) {
      developer.log('Error in getPopularRoutes: $e', name: 'SearchBusesServices', error: e, stackTrace: st);
      return Left('An unexpected error occurred');
    }
  }
}
