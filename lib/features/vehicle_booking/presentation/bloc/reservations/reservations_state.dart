part of 'reservations_bloc.dart';

sealed class ReservationsState extends Equatable {
  const ReservationsState();
  
  @override
  List<Object> get props => [];
}

final class ReservationsInitial extends ReservationsState {}






class ReservationsLoading extends ReservationsState {}

class ReservationsLoaded extends ReservationsState {
  final List<VehicleReservationModel> vehicleReservationList;

  const ReservationsLoaded(this.vehicleReservationList);

}

class ReservationsError extends ReservationsState {
  final String errorMessage;

  const ReservationsError(this.errorMessage);

}

class NoInternetAccess extends ReservationsState{}