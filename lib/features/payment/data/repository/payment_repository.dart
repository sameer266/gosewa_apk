import 'package:dartz/dartz.dart';
import 'package:gosewabooking/features/payment/data/models/data_for_payment.dart';
import 'package:gosewabooking/features/payment/data/models/request_booking_model.dart';

abstract class PaymentRepository {
  Future<Either<String, DataForPayment>> bookSeats(
      BookSeatRequestModel bookSeatRequest);

  Future<Either<String, bool>> onPaymentSuccess(String bookingId, num amount, String transactionId, {String pidx});
}
