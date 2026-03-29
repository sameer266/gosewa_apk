part of 'popular_routes_bloc.dart';

sealed class PopularRoutesEvent extends Equatable {
  const PopularRoutesEvent();

  @override
  List<Object> get props => [];
}


class FetchPopularRoutes extends PopularRoutesEvent {}
