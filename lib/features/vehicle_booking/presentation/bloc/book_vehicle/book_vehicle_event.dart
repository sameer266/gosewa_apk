part of 'book_vehicle_bloc.dart';

sealed class BookVehicleEvent extends Equatable {
  const BookVehicleEvent();

  @override
  List<Object> get props => [];
}


class BookVehicle extends BookVehicleEvent  {
  final BookVehicleRequestModel  bookRequest;

  const BookVehicle (
       this.bookRequest
      );

  @override
  List<Object> get props => [
        bookRequest
      ];
}


class BookInitial extends BookVehicleEvent  {}