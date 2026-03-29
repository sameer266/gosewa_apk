part of 'booking_history_bloc.dart';

sealed class BookingHistoryState extends Equatable {
  const BookingHistoryState();

  @override
  List<Object> get props => [];
}

final class BookingHistoryInitial extends BookingHistoryState {}

class BookingHistoryLoading extends BookingHistoryState {}

class BookingHistoryLoaded extends BookingHistoryState {
  final List<BookingHistoryModel> bookingHistory;

  const BookingHistoryLoaded(this.bookingHistory);
}

class BookingHistoryError extends BookingHistoryState {
  final String errorMessage;

  const BookingHistoryError(this.errorMessage);
}



class NoInternetAccess extends BookingHistoryState {}