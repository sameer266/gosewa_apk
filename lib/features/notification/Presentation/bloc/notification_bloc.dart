import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gosewabooking/core/network/connection_checker.dart';
import 'package:gosewabooking/features/notification/data/models/notification_model.dart';
import 'package:gosewabooking/features/notification/data/services/notification_services.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';

part 'notification_event.dart';
part 'notification_state.dart';

class NotificationBloc extends Bloc<NotificationEvent, NotificationState> {
  NotificationServices notificationServices = NotificationServices();

  NotificationBloc() : super(NotificationInitial()) {
    on<FetchNotificationList>(_onFetchNotificationList);
    on<MarkNotificationAsRead>(_onMarkAsRead);
    on<MarkAllNotificationsAsRead>(_onMarkAllAsRead);
  }

  Future<void> _onFetchNotificationList(event, emit) async {
    try {
      emit(NotificationLoading());
      if (await ConnectionCheckerImpl(InternetConnection()).isConnected) {
        final Either<String, List<NotificationDataModel>> result =
            await notificationServices.getNotificationList();
        result.fold(
          (failure) => emit(NotificationError(failure)),
          (notifications) => emit(NotificationLoaded(notifications)),
        );
      } else {
        emit(NoInternetAccess());
      }
    } catch (e) {
      emit(NotificationError(e.toString()));
    }
  }

  Future<void> _onMarkAsRead(
      MarkNotificationAsRead event, Emitter<NotificationState> emit) async {
    final current = state;
    if (current is NotificationLoaded) {
      // Optimistically update UI
      final updated = current.notificationList
          .map((n) => n.id == event.id ? n.copyWith(isRead: true) : n)
          .toList();
      emit(NotificationLoaded(updated));
      // Fire API in background
      await notificationServices.readNotification(event.id.toString());
    }
  }

  Future<void> _onMarkAllAsRead(
      MarkAllNotificationsAsRead event, Emitter<NotificationState> emit) async {
    final current = state;
    if (current is NotificationLoaded) {
      final updated = current.notificationList
          .map((n) => n.copyWith(isRead: true))
          .toList();
      emit(NotificationLoaded(updated));
      await notificationServices.readNotification(null);
    }
  }
}
