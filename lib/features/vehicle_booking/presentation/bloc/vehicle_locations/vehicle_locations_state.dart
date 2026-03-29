part of 'vehicle_locations_bloc.dart';

abstract class VehicleLocationsState extends Equatable {
  const VehicleLocationsState();

  @override
  List<Object> get props => [];
}

class VehicleLocationsInitial extends VehicleLocationsState {}

class VehicleLocationsLoading extends VehicleLocationsState {}

class VehicleLocationsLoaded extends VehicleLocationsState {
  final List<String> locations;
  const VehicleLocationsLoaded(this.locations);

  @override
  List<Object> get props => [locations];
}

class VehicleLocationsError extends VehicleLocationsState {
  final String message;
  const VehicleLocationsError(this.message);

  @override
  List<Object> get props => [message];
}

class NoInternetAccess extends VehicleLocationsState {}
