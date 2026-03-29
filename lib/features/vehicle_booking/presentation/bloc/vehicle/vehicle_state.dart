part of 'vehicle_bloc.dart';



sealed class VehicleState extends Equatable {
  const VehicleState();
  
  @override
  List<Object> get props => [];
}

final class VehicleInitial extends VehicleState {}


final class VehicleTypeInitial extends VehicleState {}

class VehicleTypeLoading extends VehicleState {}

class VehicleTypeLoaded extends VehicleState {
  final List<VehicleTypeModel> vehicleTypes;

  const VehicleTypeLoaded(this.vehicleTypes);

}

class VehicleTypeError extends VehicleState {
  final String errorMessage;

  const VehicleTypeError(this.errorMessage);

}

class NoInternetAccess extends VehicleState{}