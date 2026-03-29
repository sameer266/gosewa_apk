part of 'payment_bloc.dart';

sealed class PaymentState extends Equatable {
  const PaymentState();

  @override
  List<Object> get props => [];
}

final class PaymentInitial extends PaymentState {}

class BookingLoading extends PaymentState {}

class BookingSuccess extends PaymentState {
  final DataForPayment dataNeededForPayment;
  const BookingSuccess(this.dataNeededForPayment);
}


class BookingError extends PaymentState {
  final String errorMessage;

  const BookingError(this.errorMessage);
}

class PaymentLoading extends PaymentState {}

class PaymentSuccess extends PaymentState {}

class PaymentError extends PaymentState {
  final String errorMessage;

  const PaymentError(this.errorMessage);
}
class NoInternetAccess extends PaymentState{}