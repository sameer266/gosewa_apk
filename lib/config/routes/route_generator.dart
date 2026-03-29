import 'package:flutter/material.dart';
import 'package:gosewabooking/app.dart';
import 'package:gosewabooking/core/data/model/response/search_model.dart';
import 'package:gosewabooking/features/auth/presentation/pages/forgot_password_page.dart';
import 'package:gosewabooking/features/auth/presentation/pages/login_page.dart';
import 'package:gosewabooking/features/auth/presentation/pages/otp_page.dart';
import 'package:gosewabooking/features/auth/presentation/pages/save_password_page.dart';
import 'package:gosewabooking/features/auth/presentation/pages/signup_page.dart';
import 'package:gosewabooking/features/bus/presentation/pages/bus_detail.dart';
import 'package:gosewabooking/features/home/presentation/pages/root_page.dart';
import 'package:gosewabooking/features/route_details/presentation/pages/route_detail_page.dart';
import 'package:gosewabooking/features/vehicle_booking/domain/models/vehicle_details_model.dart';
import 'package:gosewabooking/features/vehicle_booking/presentation/pages/book_vehicle_page.dart';
import 'package:gosewabooking/features/vehicle_booking/presentation/pages/vehicle_detail_page.dart';
import 'package:gosewabooking/features/vehicle_booking/presentation/pages/vehicle_list_page.dart';

class RouteGenerator {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      //main page
      case '/':
        return MaterialPageRoute(
          builder: (_) => StartApp(),
        );

      //signup page
      case '/signup':
        return MaterialPageRoute(
          builder: (_) => const SignUpPage(),
        );

      //login page
      case '/login':
        return MaterialPageRoute(
          builder: (_) => const LoginPage(),
        );

      //otp page
      case '/OTP':
        return MaterialPageRoute(
          builder: (context) {
            final email = settings.arguments as String;
            return OTPpage(email: email);
          },
        );

      //login page
      case '/root':
        return MaterialPageRoute(
          builder: (_) => const RootHomePage(),
        );

      //save password
      case '/savePassword':
        return MaterialPageRoute(
          builder: (_) => const SavePasswordPage(),
        );

      //buses in route
      case '/busesInRoute':
        final SearchBusesModel routeDetails =
            settings.arguments as SearchBusesModel;
        return MaterialPageRoute(
          builder: (context) => RouteDetailPage(searchModel: routeDetails),
        );

      //bus seat details
      case '/busSeats':
        final args = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (context) {
            return BusDetailPage(
              source: args?['source'],
              destination: args?['destination'],
            );
          },
        );

      //vehicle list
      case '/vehicleList':
        return MaterialPageRoute(
          builder: (context) {
            return VehicleListPage();
          },
        );

      //vehicle deatail
      case '/vehicleDetail':
        return MaterialPageRoute(
          builder: (context) {
            return VehicleDetailPage();
          },
        );

      //book vehicle
      case '/bookVehicle':
        final VehicleDetailsModel vehicelData =
            settings.arguments as VehicleDetailsModel;
        return MaterialPageRoute(
          builder: (context) {
            return VehicleBookPage(
              vehicleData: vehicelData,
            );
          },
        );

      //paymentPage
      // case '/paymentPage':
      //   return MaterialPageRoute(
      //     builder: (context) {
      //       return PaymentPage();
      //     },
      //   );

    
     //ForgotPasswordPage
      case '/forgotPassword':
        return MaterialPageRoute(
          builder: (context) {
            return ForgotPasswordPage();
          },
        );

      default:
        return _errorRoute();
    }
  }

  static Route<dynamic> _errorRoute() {
    return MaterialPageRoute(builder: (_) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Error'),
        ),
        body: const Center(
          child: Text('Some ERROR occured'),
        ),
      );
    });
  }
}
