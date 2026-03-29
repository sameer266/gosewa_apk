part of 'all_routes_bloc.dart';

sealed class AllRoutesEvent extends Equatable {
  const AllRoutesEvent();

  @override
  List<Object> get props => [];
}


class FetchAllRoutes extends AllRoutesEvent {}
