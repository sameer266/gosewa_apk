import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gosewabooking/core/data/model/response/search_model.dart';
import 'package:gosewabooking/features/route_details/data/models/route_bus_model.dart';
import 'package:gosewabooking/features/route_details/data/services/buses_in_route_services.dart';
import 'package:gosewabooking/core/network/connection_checker.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';

part 'route_buses_event.dart';
part 'route_buses_state.dart';

class RouteBusesBloc extends Bloc<RouteBusesEvent, RouteBusesState> {
  BusesInRouteServices busesInRouteServices = BusesInRouteServices();
  RouteBusesBloc(this.busesInRouteServices) : super(RouteBusesInitial()) {
    on<FetchRouteBuses>(_onFetchRouteBuses);
  }

  Future<void> _onFetchRouteBuses(event, emit) async {
    try {
      emit(RouteBusesLoading());

 if (await ConnectionCheckerImpl(InternetConnection()).isConnected) {
       final Either<String, RouteBusModel> routes =
          await busesInRouteServices.getAllBusesInRoute(event.searchBusesModel);
      routes.fold(
        (failure) => emit(RouteBusesError(failure)),
        (routeDetails) => emit(RouteBusesLoaded(routeDetails)),
      );
      } else {
        emit(NoInternetAccess());
      }
      
    } catch (e) {
      emit(RouteBusesError(e.toString()));
    }
  }
}
