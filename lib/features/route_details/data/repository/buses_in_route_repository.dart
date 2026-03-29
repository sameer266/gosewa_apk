import 'package:dartz/dartz.dart';
import 'package:gosewabooking/core/data/model/response/search_model.dart';
import 'package:gosewabooking/features/route_details/data/models/route_bus_model.dart';

abstract class BusesInRouteRepository {
  Future<Either<String, RouteBusModel>> getAllBusesInRoute(
    SearchBusesModel searchRouteModel
  );
 Future<Either<String, RouteBusModel>> getAllBusesInRouteViaId(
    String routeId
  );
  
}
