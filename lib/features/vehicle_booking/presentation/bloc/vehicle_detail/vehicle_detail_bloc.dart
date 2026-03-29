
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gosewabooking/features/vehicle_booking/domain/models/vehicle_details_model.dart';
import 'package:gosewabooking/features/vehicle_booking/domain/services/vehicle_services.dart';
import 'package:gosewabooking/core/network/connection_checker.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';

part 'vehicle_detail_event.dart';
part 'vehicle_detail_state.dart';

class VehicleDetailBloc extends Bloc<VehicleDetailEvent, VehicleDetailState> {
VehicleServices vehicleServices = VehicleServices();
  VehicleDetailBloc(this.vehicleServices) : super(VehicleDetailInitial()) {
     on<FetchVehicleDetail>(_onFetchVehicleDetail);
  }

  
  Future<void> _onFetchVehicleDetail(event, emit) async {
    try {
      emit(VehicleDetailLoading());

 if (await ConnectionCheckerImpl(InternetConnection()).isConnected) {
        final Either<String, VehicleDetailsModel> vehicleTypes =
          await vehicleServices.getVehicleDetail(event.vehicleId);

      vehicleTypes.fold(
        (failure) => emit(VehicleDetailError(failure)),
        (vehicleData) => emit(VehicleDetailLoaded(vehicleData)),
      );
      } else {
        emit(NoInternetAccess());
      }
     
    } catch (e) {
      emit(VehicleDetailError(e.toString()));
    }
  }
}
