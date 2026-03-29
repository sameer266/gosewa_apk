import 'package:dartz/dartz.dart';
import 'package:gosewabooking/features/home/domain/models/bus_routes.dart';

abstract class SearchBusesRepository{
  Future<Either<String, List<AllRoutesModel>>> getAllRoutes(
    );


     Future<Either<String, List<PopularRoutesModel>>> getPopularRoutes(
    );
}
