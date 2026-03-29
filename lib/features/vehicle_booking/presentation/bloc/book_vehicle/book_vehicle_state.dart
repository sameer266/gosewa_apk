part of 'book_vehicle_bloc.dart';

sealed class BookVehicleState extends Equatable {
  const BookVehicleState();

  @override
  List<Object> get props => [];
}

final class BookVehicleInitial extends BookVehicleState {}

class BookVehicleLoading extends BookVehicleState {}

class BookVehicleSuccess extends BookVehicleState {}

class BookVehicleError extends BookVehicleState {
  final String errorMessage;

  const BookVehicleError(this.errorMessage);
}

class NoInternetAccess extends BookVehicleState {}
