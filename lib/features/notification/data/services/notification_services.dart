import 'dart:convert';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:gosewabooking/config/constants/api_config.dart';
import 'package:gosewabooking/core/data/datasource/token_storage.dart';
import 'package:gosewabooking/core/error/api_error.dart';
import 'package:gosewabooking/features/notification/data/models/notification_model.dart';
import '../../../../core/network/client_info.dart';
import '../repository/notification_repository.dart';
import 'dart:developer' as developer;

class NotificationServices implements NotificationRepository {
  final Dio _dio = getDio();

  @override
  Future<Either<String, List<NotificationDataModel>>>
      getNotificationList() async {
    try {
      String accessToken = await getAccessToken() ?? '';

      final response = await _dio.get(
        ApiConfig.baseUrl + ApiConfig.getNotifications,
        options: Options(
          headers: {
            'Authorization': 'Bearer $accessToken',
          },
        ),
      );
      developer.log('Notification', name: 'Get Notification List', level: 1000);

      if (response.statusCode == 200) {
        final notificationListData = response.data['data'];

        developer.log('Notification list found: $notificationListData',
            name: 'Notification list');
        final notificationList =
            notificationDataListFromJson(jsonEncode(notificationListData));
        return Right(notificationList);
      } else {
        return Left(
            response.data['message'] ?? 'Getting Notification list failed');
      }
    } on DioException catch (e) {
      return Left(ApiErrorHandler.handleError(e));
    } catch (e) {
      return Left('An unexpected error occurred');
    }
  }

  @override
  Future<Either<String, String>> readNotification(String? id) async {
    try {
      String accessToken = await getAccessToken() ?? '';

      final response = await _dio.get(
        ApiConfig.baseUrl + ApiConfig.readNotification + (id ?? 'all'),
        options: Options(
          headers: {
            'Authorization': 'Bearer $accessToken',
          },
        ),
      );
      developer.log('Notification', name: 'Get Notification List', level: 1000);

      if (response.statusCode == 200) {
        final notificationListData = response.data['data'];

        developer.log('Notification list found: $notificationListData',
            name: 'Notification list');
        
        return Right("read notification");
      } else {
        return Left(
            response.data['message'] ?? 'Getting Notification list failed');
      }
    } on DioException catch (e) {
      return Left(ApiErrorHandler.handleError(e));
    } catch (e) {
      return Left('An unexpected error occurred');
    }
  }
}
