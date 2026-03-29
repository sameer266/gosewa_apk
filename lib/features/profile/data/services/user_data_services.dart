import 'dart:convert';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:gosewabooking/config/constants/api_config.dart';
import 'package:gosewabooking/core/data/datasource/token_storage.dart';
import 'package:gosewabooking/core/data/model/response/user_detail_response.dart';
import 'package:gosewabooking/core/error/api_error.dart';
import 'package:gosewabooking/features/profile/data/repository/user_data_repository.dart';
import '../../../../core/network/client_info.dart';
import 'dart:developer' as developer;

class UserDataServices implements UserDataRepository {
  final Dio _dio = getDio();

  @override
  Future<Either<String, UserDataModel>> getUserData() async {
    try {
       String accessToken = await getAccessToken() ?? '';
      final response = await _dio.get(
        ApiConfig.baseUrl + ApiConfig.onGetUserProfile,
        options: Options(
          headers: {
            'Authorization': 'Bearer $accessToken',
          },
        ),
      );
     
      developer.log('Get User Data', name: 'get user data', level: 1000);

      if (response.statusCode == 200) {
         final userData = response.data;

        developer.log('User Data : ${jsonEncode(userData )}',
            name: 'user data');

        final newUserData = userDataModelFromJson(jsonEncode(userData));

        return Right(newUserData);
      } else {
        return Left(response.data['message'] ?? 'User Data not received');
      }
    } on DioException catch (e) {
      return Left(ApiErrorHandler.handleError(e));
    } catch (e) {
      return Left('An unexpected error occurred');
    }
  }

 

}
