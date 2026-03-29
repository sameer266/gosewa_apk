import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gosewabooking/core/widgets/splash_screen.dart';
import 'package:gosewabooking/features/auth/presentation/bloc/auth_bloc/auth_bloc.dart';
import 'package:gosewabooking/features/bookings/presentation/bloc/booking_history/booking_history_bloc.dart';
import 'package:gosewabooking/features/home/presentation/bloc/all_routes/all_routes_bloc.dart';
import 'package:gosewabooking/features/home/presentation/bloc/popular_routes/popular_routes_bloc.dart';
import 'package:gosewabooking/features/notification/Presentation/bloc/notification_bloc.dart';
import 'package:gosewabooking/features/profile/presentation/bloc/bloc/profile_bloc.dart';
import 'package:gosewabooking/features/vehicle_booking/presentation/bloc/reservations/reservations_bloc.dart';
import 'package:gosewabooking/features/vehicle_booking/presentation/bloc/vehicle/vehicle_bloc.dart';

class StartApp extends StatelessWidget {
  const StartApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(listener: (context, state) async {
      if (state is AuthLoading) {
        // Still checking — stay on splash
      } else if (state is AuthInitial) {
        // Only navigate to login after a real state transition,
        // not on the very first build (handled by CheckUserRequested)
        Navigator.pushNamedAndRemoveUntil(
          // ignore: use_build_context_synchronously
          context, '/login', (route) => false);
      } else if (state is SignUpSuccess) {
        Navigator.pushNamedAndRemoveUntil(
          // ignore: use_build_context_synchronously
          context, '/login', (route) => false);
      } else if (state is LoginSuccess) {
        // Trigger all authenticated blocs now that user is logged in
        // ignore: use_build_context_synchronously
        context.read<ProfileBloc>().add(FetchProfile());
        // ignore: use_build_context_synchronously
        context.read<NotificationBloc>().add(FetchNotificationList());
        // ignore: use_build_context_synchronously
        context.read<BookingHistoryBloc>().add(FetchBookingHistory());
        // ignore: use_build_context_synchronously
        context.read<ReservationsBloc>().add(FetchVehiclesReservations());
        // Home screen data — requires auth token to be saved first
        // ignore: use_build_context_synchronously
        context.read<AllRoutesBloc>().add(FetchAllRoutes());
        // ignore: use_build_context_synchronously
        context.read<PopularRoutesBloc>().add(FetchPopularRoutes());
        // ignore: use_build_context_synchronously
        context.read<VehicleBloc>().add(FetchVehiclesTypes());
        Navigator.pushNamedAndRemoveUntil(
          // ignore: use_build_context_synchronously
          context, '/root', (route) => false,
        );
      } else if (state is LoginFailure ||
          state is SignUpFailure ||
          state is OTPFailure ||
          state is SetPasswordFailure) {
        Navigator.pushNamedAndRemoveUntil(
            // ignore: use_build_context_synchronously
            context, '/login', (route) => false);
      }
    }, builder: (context, state) {
      return const SplashScreen();
    });
  }
}
