import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gosewabooking/features/bus/data/models/bus_seats.dart';
import 'package:gosewabooking/features/bus/data/services/bus_seats.dart';
import 'package:gosewabooking/features/bus/data/services/seat_sse_service.dart';
import 'package:gosewabooking/core/network/connection_checker.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';

part 'bus_seats_event.dart';
part 'bus_seats_state.dart';

class BusSeatsBloc extends Bloc<BusSeatsEvent, BusSeatsState> {
  BusSeatsDetailsServices busSeatsDetailsServices = BusSeatsDetailsServices();

  SeatSSEService? _sseService;
  StreamSubscription? _sseSub;

  BusSeatsBloc(this.busSeatsDetailsServices) : super(BusSeatsInitial()) {
    on<FetchBusSeats>(_onFetchBusSeats);
    on<SeatLayoutUpdatedViaSSE>(_onSeatLayoutUpdatedViaSSE);
  }

  // ── Initial REST load ─────────────────────────────────────────────────────
  Future<void> _onFetchBusSeats(FetchBusSeats event, Emitter<BusSeatsState> emit) async {
    try {
      emit(BusSeatsLoading());

      if (!await ConnectionCheckerImpl(InternetConnection()).isConnected) {
        emit(NoInternetAccess());
        return;
      }

      final Either<String, BusSeatsDetailsModel> result =
          await busSeatsDetailsServices.getBusSeatsDetails(event.busId);

      result.fold(
        (failure) => emit(BusSeatsError(failure)),
        (seatsDetails) {
          emit(BusSeatsLoaded(seatsDetails));
          // Start SSE after the initial load succeeds
          _startSSE(event.busId);
        },
      );
    } catch (e) {
      emit(BusSeatsError(e.toString()));
    }
  }

  // ── SSE layout push ───────────────────────────────────────────────────────
  Future<void> _onSeatLayoutUpdatedViaSSE(
      SeatLayoutUpdatedViaSSE event, Emitter<BusSeatsState> emit) async {
    final currentState = state;
    if (currentState is BusSeatsLoaded) {
      // Patch only the layout_data inside the existing model
      final updated = currentState.seatsDetails.copyWithLayout(event.layoutData);
      emit(BusSeatsLoaded(updated));
    }
  }

  // ── SSE lifecycle ─────────────────────────────────────────────────────────
  void _startSSE(String scheduleId) {
    _sseService?.dispose();
    _sseSub?.cancel();

    _sseService = SeatSSEService(scheduleId: scheduleId);

    _sseSub = _sseService!.stream.listen((event) {
      if (event.layout != null) {
        add(SeatLayoutUpdatedViaSSE(event.layout!));
      }
    });

    _sseService!.connect();
  }

  void pauseSSE() => _sseService?.dispose();

  void resumeSSE(String scheduleId) => _startSSE(scheduleId);

  @override
  Future<void> close() {
    _sseSub?.cancel();
    _sseService?.dispose();
    return super.close();
  }
}
