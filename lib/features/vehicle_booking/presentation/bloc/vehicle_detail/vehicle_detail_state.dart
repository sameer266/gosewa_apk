part of 'vehicle_detail_bloc.dart';

sealed class VehicleDetailState extends Equatable {
  const VehicleDetailState();
  
  @override
  List<Object> get props => [];
}

final class VehicleDetailInitial extends VehicleDetailState {}





class VehicleDetailLoading extends VehicleDetailState {}

class VehicleDetailLoaded extends VehicleDetailState {
  final VehicleDetailsModel vehicleData;

  const VehicleDetailLoaded(this.vehicleData);

}

class VehicleDetailError extends VehicleDetailState {
  final String errorMessage;

  const VehicleDetailError(this.errorMessage);

}




class NoInternetAccess extends VehicleDetailState{}