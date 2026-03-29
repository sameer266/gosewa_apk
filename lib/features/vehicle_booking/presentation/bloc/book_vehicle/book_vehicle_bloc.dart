import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gosewabooking/features/vehicle_booking/domain/models/book_vehicle_model.dart';
import 'package:gosewabooking/features/vehicle_booking/domain/services/vehicle_services.dart';
import 'package:gosewabooking/core/network/connection_checker.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';

part 'book_vehicle_event.dart';
part 'book_vehicle_state.dart';

class BookVehicleBloc extends Bloc<BookVehicleEvent, BookVehicleState> {
  VehicleServices vehicleServices = VehicleServices();
  BookVehicleBloc(this.vehicleServices) : super(BookVehicleInitial()) {
    on<BookVehicle>(_onBookVehicle);
    on<BookInitial>(_onBookInitial);
  }
  Future<void> _onBookInitial(event, emit) async {
    emit(BookVehicleInitial());
  }

  Future<void> _onBookVehicle(event, emit) async {
    try {
      emit(BookVehicleLoading());

 if (await ConnectionCheckerImpl(InternetConnection()).isConnected) {
        final Either<String, String> bookVehicle =
          await vehicleServices.reqBookVehicle(event.bookRequest);

      bookVehicle.fold(
        (failure) => emit(BookVehicleError(failure)),
        (success) => emit(BookVehicleSuccess()),
      );
      } else {
        emit(NoInternetAccess());
      }
     
    } catch (e) {
      emit(BookVehicleError(e.toString()));
    }
  }
}
