part of 'route_buses_bloc.dart';

sealed class RouteBusesState extends Equatable {
  const RouteBusesState();
  
  @override
  List<Object> get props => [];
}

final class RouteBusesInitial extends RouteBusesState {}


class RouteBusesLoading extends RouteBusesState {}

class RouteBusesLoaded extends RouteBusesState  {
  final RouteBusModel routeDetails;

  const RouteBusesLoaded(this.routeDetails);

}

class RouteBusesError extends RouteBusesState  {
  final String errorMessage;

  const RouteBusesError(this.errorMessage);

}

class NoInternetAccess extends RouteBusesState{}