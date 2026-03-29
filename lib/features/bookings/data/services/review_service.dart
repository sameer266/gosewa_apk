import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:gosewabooking/config/constants/api_config.dart';
import 'package:gosewabooking/core/error/api_error.dart';
import 'package:gosewabooking/core/network/client_info.dart';

class ReviewService {
  late final Future<Dio> _dioFuture = getDioWithToken();

  Future<Either<String, bool>> submitReview({
    required int busId,
    required int rating,
    required String comment,
    int? routeId,
  }) async {
    try {
      final dio = await _dioFuture;
      final response = await dio.post(
        '${ApiConfig.baseUrl}${ApiConfig.submitReview}',
        data: {
          'bus_id': busId,
          'rating': rating,
          'comment': comment,
          if (routeId != null) 'route_id': routeId,
        },
      );
      if (response.statusCode == 200 && response.data['success'] == true) {
        return const Right(true);
      }
      return Left(response.data['error'] ?? 'Failed to submit review');
    } on DioException catch (e) {
      return Left(ApiErrorHandler.handleError(e));
    } catch (e) {
      return Left('An unexpected error occurred');
    }
  }
}
