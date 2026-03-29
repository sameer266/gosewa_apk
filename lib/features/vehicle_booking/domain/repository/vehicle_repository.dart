import 'package:dartz/dartz.dart';
import 'package:gosewabooking/features/vehicle_booking/domain/models/book_vehicle_model.dart';
import 'package:gosewabooking/features/vehicle_booking/domain/models/vehicle_details_model.dart';
import 'package:gosewabooking/features/vehicle_booking/domain/models/vehicle_reservations_model.dart';
import 'package:gosewabooking/features/vehicle_booking/domain/models/vehicle_type_model.dart';

abstract class VehicleRepository {
  Future<Either<String, List<VehicleTypeModel>>> getVehicleTypes();

  Future<Either<String, List<VehicleDetailsModel>>> getVehicleList(
      int vehicleTypeId);

  Future<Either<String, List<VehicleDetailsModel>>> getVehicleListViaSource(
      String source);

  Future<Either<String, VehicleDetailsModel>> getVehicleDetail(int id);

  Future<Either<String, String>> reqBookVehicle(
      BookVehicleRequestModel bookRequest);

  Future<Either<String, List<VehicleReservationModel>>>
      getVehicleReservations();

  Future<Either<String, List<String>>> getVehicleLocations();
}
