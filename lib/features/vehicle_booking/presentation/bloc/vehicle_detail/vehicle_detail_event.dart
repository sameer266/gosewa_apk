part of 'vehicle_detail_bloc.dart';

sealed class VehicleDetailEvent extends Equatable {
  const VehicleDetailEvent();

  @override
  List<Object> get props => [];
}


class FetchVehicleDetail extends VehicleDetailEvent {
 final int vehicleId;

  const FetchVehicleDetail (
       this.vehicleId
      );

  @override
  List<Object> get props => [
        vehicleId
      ];
}
