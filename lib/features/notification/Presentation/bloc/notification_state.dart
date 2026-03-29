part of 'notification_bloc.dart';

sealed class NotificationState extends Equatable {
  const NotificationState();

  @override
  List<Object> get props => [];
}

final class NotificationInitial extends NotificationState {}

class NotificationLoading extends NotificationState {}

class NotificationLoaded extends NotificationState {
  final List<NotificationDataModel> notificationList;

  const NotificationLoaded(this.notificationList);
}

class NotificationError extends NotificationState {
  final String errorMessage;

  const NotificationError(this.errorMessage);
}

class NoInternetAccess extends NotificationState {}
