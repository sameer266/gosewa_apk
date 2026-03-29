part of 'route_buses_bloc.dart';

sealed class RouteBusesEvent extends Equatable {
  const RouteBusesEvent();

  @override
  List<Object> get props => [];
}


class FetchRouteBuses extends RouteBusesEvent {
   final SearchBusesModel searchBusesModel;

  const FetchRouteBuses(this.searchBusesModel);

  @override
  List<Object> get props => [  searchBusesModel
];
}
