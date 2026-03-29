import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gosewabooking/features/vehicle_booking/domain/models/vehicle_details_model.dart';
import 'package:gosewabooking/features/vehicle_booking/domain/services/vehicle_services.dart';
import 'package:gosewabooking/core/network/connection_checker.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';

part 'vehicle_list_event.dart';
part 'vehicle_list_state.dart';

class VehicleListBloc extends Bloc<VehicleListEvent, VehicleListState> {
  VehicleServices vehicleServices = VehicleServices();
  VehicleListBloc(this.vehicleServices) : super(VehicleListInitial()) {
    on<FetchVehiclesDetailList>(_onFetchVehiclesDetailList);
    on<FetchVehiclesDetailListViaSource>(_onFetchVehiclesDetailListViaSource);
  }

  Future<void> _onFetchVehiclesDetailListViaSource(event, emit) async {
    try {
      emit(VehicleListLoading());

      if (await ConnectionCheckerImpl(InternetConnection()).isConnected) {
        final Either<String, List<VehicleDetailsModel>> vehicleTypes =
            await vehicleServices.getVehicleListViaSource(event.source);
        vehicleTypes.fold(
          (failure) => emit(VehicleListError(failure)),
          (vehicleTypes) => emit(VehicleListLoaded(vehicleTypes)),
        );
      } else {
        emit(NoInternetAccess());
      }
    } catch (e) {
      emit(VehicleListError(e.toString()));
    }
  }

  Future<void> _onFetchVehiclesDetailList(event, emit) async {
    try {
      emit(VehicleListLoading());

      if (await ConnectionCheckerImpl(InternetConnection()).isConnected) {
        final Either<String, List<VehicleDetailsModel>> vehicleTypes =
            await vehicleServices.getVehicleList(event.vehicleTypeId);
        vehicleTypes.fold(
          (failure) => emit(VehicleListError(failure)),
          (vehicleTypes) => emit(VehicleListLoaded(vehicleTypes)),
        );
      } else {
        emit(NoInternetAccess());
      }
    } catch (e) {
      emit(VehicleListError(e.toString()));
    }
  }
}
