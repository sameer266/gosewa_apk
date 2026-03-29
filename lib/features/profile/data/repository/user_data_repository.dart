import 'package:dartz/dartz.dart';
import 'package:gosewabooking/core/data/model/response/user_detail_response.dart';


abstract class UserDataRepository {
  Future<Either<String,  UserDataModel>> getUserData();
}
