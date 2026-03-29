part of 'vehicle_list_bloc.dart';

sealed class VehicleListEvent extends Equatable {
  const VehicleListEvent();

  @override
  List<Object> get props => [];
}

class FetchVehiclesDetailList extends VehicleListEvent {
  final int vehicleTypeId;

  const FetchVehiclesDetailList(
       this.vehicleTypeId
      );

  @override
  List<Object> get props => [
        vehicleTypeId
      ];
}


class FetchVehiclesDetailListViaSource extends VehicleListEvent {
  final String source;

  const FetchVehiclesDetailListViaSource(
       this.source
      );

  @override
  List<Object> get props => [
        source
      ];
}
