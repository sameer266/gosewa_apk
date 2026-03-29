
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gosewabooking/features/vehicle_booking/domain/models/vehicle_type_model.dart';
import 'package:gosewabooking/features/vehicle_booking/domain/services/vehicle_services.dart';
import 'package:gosewabooking/core/network/connection_checker.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';

part 'vehicle_event.dart';
part 'vehicle_state.dart';

class VehicleBloc extends Bloc<VehicleEvent, VehicleState> {
  VehicleServices vehicleServices = VehicleServices();
  VehicleBloc(this.vehicleServices) : super(VehicleInitial()) {
    on<FetchVehiclesTypes>(_onFetchVehiclesTypes);
  }

  Future<void> _onFetchVehiclesTypes(event, emit) async {
    try {
      emit(VehicleTypeLoading());

 if (await ConnectionCheckerImpl(InternetConnection()).isConnected) {
        final Either<String, List<VehicleTypeModel>> vehicleTypes =
          await vehicleServices.getVehicleTypes();

      vehicleTypes.fold(
        (failure) => emit(VehicleTypeError(failure)),
        (vehicleTypes) => emit(VehicleTypeLoaded(vehicleTypes)),
      );
      } else {
        emit(NoInternetAccess());
      }
     
    } catch (e) {
      emit(VehicleTypeError(e.toString()));
    }
  }
}
