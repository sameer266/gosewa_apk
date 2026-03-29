import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gosewabooking/features/home/domain/models/bus_routes.dart';
import 'package:gosewabooking/features/home/domain/services/bus_routes_services.dart';
import 'package:gosewabooking/core/network/connection_checker.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';

part 'all_routes_event.dart';
part 'all_routes_state.dart';

class AllRoutesBloc extends Bloc<AllRoutesEvent, AllRoutesState> {
  SearchBusesServices searchBusesServices = SearchBusesServices();
  AllRoutesBloc(this.searchBusesServices) : super(AllRoutesInitial()) {
    on<FetchAllRoutes>(_onFetchAllRoutes);
  }

Future<void> _onFetchAllRoutes(event, emit) async {
  try {
    emit(AllRoutesLoading());

    if (await ConnectionCheckerImpl(InternetConnection()).isConnected) {
      final Either<String, List<AllRoutesModel>> routes =
          await searchBusesServices.getAllRoutes();

      routes.fold(
        (failure) {
          print("❌ Error: $failure");
          emit(AllRoutesError(failure));
        },
        (routesList) {
          // 🔥 PRINT ROUTES LIST HERE
          print("✅ Routes Loaded: ${routesList.length}");

          for (var route in routesList) {
            print("Route: ${route}");
          }

          emit(AllRoutesLoaded(routesList));
        },
      );
    } else {
      print("❌ No Internet");
      emit(NoInternetAccess());
    }
  } catch (e) {
    print("❌ Exception: $e");
    emit(AllRoutesError(e.toString()));
  }
}

}
