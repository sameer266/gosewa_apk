import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gosewabooking/core/constants/navigator_key.dart';
import 'package:gosewabooking/config/routes/route_generator.dart';
import 'package:gosewabooking/config/theme/theme.dart';
import 'package:gosewabooking/features/auth/presentation/bloc/auth_bloc/auth_bloc.dart';
import 'package:gosewabooking/features/bookings/data/services/booking_history_services.dart';
import 'package:gosewabooking/features/bookings/presentation/bloc/booking_history/booking_history_bloc.dart';
import 'package:gosewabooking/features/bus/data/services/bus_seats.dart';
import 'package:gosewabooking/features/bus/presentation/bloc/bus_seats/bus_seats_bloc.dart';
import 'package:gosewabooking/features/home/domain/services/bus_routes_services.dart';
import 'package:gosewabooking/features/home/presentation/bloc/all_routes/all_routes_bloc.dart';
import 'package:gosewabooking/features/home/presentation/bloc/popular_routes/popular_routes_bloc.dart';
import 'package:gosewabooking/features/notification/Presentation/bloc/notification_bloc.dart';
import 'package:gosewabooking/features/payment/data/services/payment_services.dart';
import 'package:gosewabooking/features/payment/presentation/bloc/payment/payment_bloc.dart';
import 'package:gosewabooking/features/profile/presentation/bloc/bloc/profile_bloc.dart';
import 'package:gosewabooking/features/route_details/data/services/buses_in_route_services.dart';
import 'package:gosewabooking/features/route_details/presentation/bloc/route_buses/route_buses_bloc.dart';
import 'package:gosewabooking/features/vehicle_booking/domain/services/vehicle_services.dart';
import 'package:gosewabooking/features/vehicle_booking/presentation/bloc/book_vehicle/book_vehicle_bloc.dart';
import 'package:gosewabooking/features/vehicle_booking/presentation/bloc/reservations/reservations_bloc.dart';
import 'package:gosewabooking/features/vehicle_booking/presentation/bloc/vehicle/vehicle_bloc.dart';
import 'package:gosewabooking/features/vehicle_booking/presentation/bloc/vehicle_detail/vehicle_detail_bloc.dart';
import 'package:gosewabooking/features/vehicle_booking/presentation/bloc/vehicle_list/vehicle_list_bloc.dart';
import 'package:gosewabooking/features/vehicle_booking/presentation/bloc/vehicle_locations/vehicle_locations_bloc.dart';
import 'package:flutter/services.dart';
import 'package:upgrader/upgrader.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations(
    [
      DeviceOrientation.portraitUp,
    ],
  );

  runApp(UpgradeAlert(
    upgrader: Upgrader(
        debugLogging: false,
        durationUntilAlertAgain: const Duration(days: 3)),
    child: const MyApp(),
  ));
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  static const double maxAppWidth = 500;
  @override
  Widget build(BuildContext context) {
   return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => AuthBloc()..add(CheckUserRequested()),
        ),
        // ProfileBloc and NotificationBloc should only fetch after login,
        // not during app startup before auth is confirmed
        BlocProvider(
          create: (context) => ProfileBloc(),
        ),
        BlocProvider(
          create: (context) => NotificationBloc(),
        ),
        // AllRoutes and PopularRoutes require auth — fired after login in app.dart
        BlocProvider(
          create: (context) => AllRoutesBloc(SearchBusesServices()),
        ),
        BlocProvider(
          create: (context) => PopularRoutesBloc(SearchBusesServices()),
        ),
        BlocProvider(
          create: (context) => RouteBusesBloc(BusesInRouteServices()),
        ),
        // These require auth — don't fire on startup, fire after login
        BlocProvider(
          create: (context) => ReservationsBloc(),
        ),
        BlocProvider(
          create: (context) => BookingHistoryBloc(BookingHistoryServices()),
        ),
        BlocProvider(
          create: (context) => BusSeatsBloc(BusSeatsDetailsServices()),
        ),
        BlocProvider(
          create: (context) =>
              VehicleBloc(VehicleServices())..add(FetchVehiclesTypes()),
        ),
        BlocProvider(create: (context) => VehicleListBloc(VehicleServices())),
        BlocProvider(
          create: (context) => VehicleDetailBloc(VehicleServices()),
        ),
        BlocProvider(
          create: (context) => BookVehicleBloc(VehicleServices()),
        ),
        BlocProvider(
          create: (context) => VehicleLocationsBloc(VehicleServices()),
        ),
        BlocProvider(
          create: (context) => PaymentBloc(PaymentServices()),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Booking App',
        theme: lightModeTheme,
        navigatorKey: navigatorKey,
        initialRoute: '/',
        builder: (context, child) {
          return Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxAppWidth),
              child: child,
            ),
          );
        },
        onGenerateRoute: RouteGenerator.generateRoute,
      ),
    );
  }
}
