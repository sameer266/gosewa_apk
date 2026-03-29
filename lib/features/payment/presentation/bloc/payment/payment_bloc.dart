import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gosewabooking/features/payment/data/models/data_for_payment.dart';
import 'package:gosewabooking/features/payment/data/models/request_booking_model.dart';
import 'package:gosewabooking/features/payment/data/services/payment_services.dart';
import 'package:gosewabooking/core/network/connection_checker.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';

part 'payment_event.dart';
part 'payment_state.dart';

class PaymentBloc extends Bloc<PaymentEvent, PaymentState> {
  PaymentServices paymentServices = PaymentServices();
  PaymentBloc(this.paymentServices) : super(PaymentInitial()) {
    on<CheckBooking>(_onCheckBooking);
    on<CheckPayment>(_onCheckPayment);
  }
  Future<void> _onCheckPayment(event, emit) async {
    emit(PaymentLoading());
  }

  Future<void> _onCheckBooking(event, emit) async {
    try {
      emit(BookingLoading());

 if (await ConnectionCheckerImpl(InternetConnection()).isConnected) {
        final Either<String, DataForPayment> bookSeats =
          await paymentServices.bookSeats(event.bookSeatRequest);
     
      bookSeats.fold(
        (failure) => emit(BookingError(failure)),
        (data) => emit(BookingSuccess(data)),
      );
      } else {
        emit(NoInternetAccess());
      }
     
    } catch (e) {
      emit(BookingError(e.toString()));
    }
  }
}
