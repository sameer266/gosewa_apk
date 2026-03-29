import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gosewabooking/core/network/connection_checker.dart';
import 'package:gosewabooking/features/vehicle_booking/domain/models/vehicle_reservations_model.dart';
import 'package:gosewabooking/features/vehicle_booking/domain/services/vehicle_services.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';

part 'reservations_event.dart';
part 'reservations_state.dart';

class ReservationsBloc extends Bloc<ReservationsEvent, ReservationsState> {
  VehicleServices vehicleServices = VehicleServices();
  ReservationsBloc() : super(ReservationsInitial()) {
    on<FetchVehiclesReservations>(_onFetchVehiclesReservations);
  }

  Future<void> _onFetchVehiclesReservations(event, emit) async {
    try {
      emit(ReservationsLoading());

      if (await ConnectionCheckerImpl(InternetConnection()).isConnected) {
        final Either<String,  List<VehicleReservationModel>> vehicleReservations =
            await vehicleServices.getVehicleReservations();
        vehicleReservations.fold(
          (failure) => emit(ReservationsError(failure)),
          (vehicleReservations) => emit(ReservationsLoaded(vehicleReservations)),
        );
      } else {
        emit(NoInternetAccess());
      }
    } catch (e) {
      emit(ReservationsError(e.toString()));
    }
  }
}
