import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gosewabooking/core/network/connection_checker.dart';
import 'package:gosewabooking/features/vehicle_booking/domain/services/vehicle_services.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';

part 'vehicle_locations_event.dart';
part 'vehicle_locations_state.dart';

class VehicleLocationsBloc extends Bloc<VehicleLocationsEvent, VehicleLocationsState> {
  final VehicleServices vehicleServices;

  VehicleLocationsBloc(this.vehicleServices) : super(VehicleLocationsInitial()) {
    on<FetchVehicleLocations>(_onFetchVehicleLocations);
  }

  Future<void> _onFetchVehicleLocations(event, emit) async {
    try {
      emit(VehicleLocationsLoading());

      if (await ConnectionCheckerImpl(InternetConnection()).isConnected) {
        final Either<String, List<String>> result = await vehicleServices.getVehicleLocations();
        result.fold(
          (failure) => emit(VehicleLocationsError(failure)),
          (locations) => emit(VehicleLocationsLoaded(locations)),
        );
      } else {
        emit(NoInternetAccess());
      }
    } catch (e) {
      emit(VehicleLocationsError(e.toString()));
    }
  }
}
