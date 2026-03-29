part of 'bus_seats_bloc.dart';

sealed class BusSeatsState extends Equatable {
  const BusSeatsState();

  @override
  List<Object> get props => [];
}

final class BusSeatsInitial extends BusSeatsState {}

class BusSeatsLoading extends BusSeatsState {}

class BusSeatsLoaded extends BusSeatsState {
  final BusSeatsDetailsModel seatsDetails;

  const BusSeatsLoaded(this.seatsDetails);

  @override
  List<Object> get props => [seatsDetails];
}

class BusSeatsError extends BusSeatsState {
  final String errorMessage;

  const BusSeatsError(this.errorMessage);

  @override
  List<Object> get props => [errorMessage];
}

class NoInternetAccess extends BusSeatsState {}
