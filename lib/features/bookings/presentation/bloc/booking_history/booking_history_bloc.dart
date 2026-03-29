import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gosewabooking/features/bookings/data/models/booking_history.dart';
import 'package:gosewabooking/features/bookings/data/services/booking_history_services.dart';
import 'package:gosewabooking/core/network/connection_checker.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
part 'booking_history_event.dart';
part 'booking_history_state.dart';

class BookingHistoryBloc
    extends Bloc<BookingHistoryEvent, BookingHistoryState> {
  BookingHistoryServices bookingHistoryServices = BookingHistoryServices();
  BookingHistoryBloc(this.bookingHistoryServices)
      : super(BookingHistoryInitial()) {
    on<FetchBookingHistory>(_onFetchBookingHistory);
  }

  Future<void> _onFetchBookingHistory(event, emit) async {
    try {
      emit(BookingHistoryLoading());
      if (await ConnectionCheckerImpl(InternetConnection()).isConnected) {
        final Either<String, List<BookingHistoryModel>> routes =
            await bookingHistoryServices.getBookingHistroy();
        routes.fold(
          (failure) => emit(BookingHistoryError(failure)),
          (bookingHistory) => emit(BookingHistoryLoaded(bookingHistory)),
        );
      } else {
        emit(NoInternetAccess());
      }
    } catch (e) {
      emit(BookingHistoryError(e.toString()));
    }
  }
}

