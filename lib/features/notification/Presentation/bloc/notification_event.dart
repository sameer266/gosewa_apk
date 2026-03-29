part of 'notification_bloc.dart';

sealed class NotificationEvent extends Equatable {
  const NotificationEvent();

  @override
  List<Object> get props => [];
}

class FetchNotificationList extends NotificationEvent {
  const FetchNotificationList();
}

class MarkNotificationAsRead extends NotificationEvent {
  final int id;
  const MarkNotificationAsRead(this.id);

  @override
  List<Object> get props => [id];
}

class MarkAllNotificationsAsRead extends NotificationEvent {
  const MarkAllNotificationsAsRead();
}
