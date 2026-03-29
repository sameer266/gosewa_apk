part of 'popular_routes_bloc.dart';

sealed class PopularRoutesState extends Equatable {
  const PopularRoutesState();
  
  @override
  List<Object> get props => [];
}

final class PopularRoutesInitial extends PopularRoutesState {}

class PopularRoutesLoading extends PopularRoutesState {}

class PopularRoutesLoaded extends PopularRoutesState {
  final List<PopularRoutesModel> routes;

  const PopularRoutesLoaded(this.routes);

}

class PopularRoutesError extends PopularRoutesState {
  final String errorMessage;

  const PopularRoutesError(this.errorMessage);

}
class NoInternetAccess extends PopularRoutesState{}
