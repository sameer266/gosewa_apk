part of 'payment_bloc.dart';

sealed class PaymentEvent extends Equatable {
  const PaymentEvent();

  @override
  List<Object> get props => [];
}

class CheckBooking extends PaymentEvent {
 final BookSeatRequestModel bookSeatRequest;
  const CheckBooking( this.bookSeatRequest);

  @override
  List<Object> get props => [
    bookSeatRequest
  ];
}

class CheckPayment extends PaymentEvent {
  const CheckPayment();

  @override
  List<Object> get props => [];
}
