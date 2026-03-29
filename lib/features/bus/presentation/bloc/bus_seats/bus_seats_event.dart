part of 'bus_seats_bloc.dart';

sealed class BusSeatsEvent extends Equatable {
  const BusSeatsEvent();

  @override
  List<Object> get props => [];
}

/// Initial load — fetches full seat layout via REST
class FetchBusSeats extends BusSeatsEvent {
  final String busId;
  const FetchBusSeats(this.busId);
  @override
  List<Object> get props => [busId];
}

/// Fired internally when SSE pushes a layout update from the server
class SeatLayoutUpdatedViaSSE extends BusSeatsEvent {
  final List<dynamic> layoutData;
  const SeatLayoutUpdatedViaSSE(this.layoutData);
  @override
  List<Object> get props => [layoutData];
}
