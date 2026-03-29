import 'package:dartz/dartz.dart';
import 'package:gosewabooking/features/notification/data/models/notification_model.dart';

abstract class NotificationRepository {
 

  Future<Either<String, List<NotificationDataModel>>> getNotificationList();

  Future<Either<String, String >> readNotification(String? id);
}

