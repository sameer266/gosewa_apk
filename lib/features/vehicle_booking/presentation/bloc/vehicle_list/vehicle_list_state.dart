part of 'vehicle_list_bloc.dart';

sealed class VehicleListState extends Equatable {
  const VehicleListState();
  
  @override
  List<Object> get props => [];
}










final class VehicleListInitial extends VehicleListState {}

class VehicleListLoading extends VehicleListState {}

class VehicleListLoaded extends VehicleListState {
  final List<VehicleDetailsModel> vehicleList;

  const VehicleListLoaded(this.vehicleList);

}

class VehicleListError extends VehicleListState {
  final String errorMessage;

  const VehicleListError(this.errorMessage);

}

class NoInternetAccess extends VehicleListState{}