part of 'all_routes_bloc.dart';

sealed class AllRoutesState extends Equatable {
  const AllRoutesState();
  
  @override
  List<Object> get props => [];
}

final class AllRoutesInitial extends AllRoutesState {}

class AllRoutesLoading extends AllRoutesState {}

class AllRoutesLoaded extends AllRoutesState {
  final List<AllRoutesModel> routes;

  const AllRoutesLoaded(this.routes);

}

class AllRoutesError extends AllRoutesState {
  final String errorMessage;

  const AllRoutesError(this.errorMessage);

}

class NoInternetAccess extends AllRoutesState{}