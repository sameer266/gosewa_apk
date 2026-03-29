import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gosewabooking/features/home/domain/models/bus_routes.dart';
import 'package:gosewabooking/features/home/domain/services/bus_routes_services.dart';
import 'package:gosewabooking/core/network/connection_checker.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';

part 'popular_routes_event.dart';
part 'popular_routes_state.dart';

class PopularRoutesBloc extends Bloc<PopularRoutesEvent, PopularRoutesState> {
  SearchBusesServices searchBusesServices = SearchBusesServices();
  PopularRoutesBloc(this.searchBusesServices) : super(PopularRoutesInitial()) {
    on<FetchPopularRoutes>(_onFetchPopularRoutes);
  }

  Future<void> _onFetchPopularRoutes(event, emit) async {
    try {
      emit(PopularRoutesLoading());

 if (await ConnectionCheckerImpl(InternetConnection()).isConnected) {
        final Either<String, List<PopularRoutesModel>> routes =
          await searchBusesServices.getPopularRoutes();

      routes.fold(
        (failure) => emit(PopularRoutesError(failure)),
        (routes) => emit(PopularRoutesLoaded(routes)),
      );
      } else {
        emit(NoInternetAccess());
      }
     
    } catch (e) {
      emit(PopularRoutesError(e.toString()));
    }
  }
}
