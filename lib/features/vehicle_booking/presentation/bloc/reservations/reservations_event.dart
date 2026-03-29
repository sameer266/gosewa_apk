part of 'reservations_bloc.dart';

sealed class ReservationsEvent extends Equatable {
  const ReservationsEvent();

  @override
  List<Object> get props => [];
}


class FetchVehiclesReservations extends ReservationsEvent {
  

  const FetchVehiclesReservations(
      );

}
