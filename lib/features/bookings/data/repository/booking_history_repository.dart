import 'package:dartz/dartz.dart';
import 'package:gosewabooking/features/bookings/data/models/booking_history.dart';


abstract class BookingHistoryRepository {
  Future<Either<String, List<BookingHistoryModel>>> getBookingHistroy(
  );

  
}

