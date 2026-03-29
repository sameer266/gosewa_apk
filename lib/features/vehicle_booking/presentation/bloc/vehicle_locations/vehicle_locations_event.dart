part of 'vehicle_locations_bloc.dart';

abstract class VehicleLocationsEvent extends Equatable {
  const VehicleLocationsEvent();

  @override
  List<Object> get props => [];
}

class FetchVehicleLocations extends VehicleLocationsEvent {
  const FetchVehicleLocations();
}
