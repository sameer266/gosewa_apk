import 'package:dartz/dartz.dart';
import 'package:gosewabooking/features/bus/data/models/bus_seats.dart';
abstract class BusSeatsDetailsRepository {
  Future<Either<String, BusSeatsDetailsModel>> getBusSeatsDetails(
    String busId
    
  );
 
}
