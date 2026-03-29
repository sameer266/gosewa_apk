import 'dart:convert';
import 'package:gosewabooking/features/bookings/data/models/booking_history.dart';

DashboardStats dashboardStatsFromJson(String str) =>
    DashboardStats.fromJson(json.decode(str));

class DashboardStats {
  final int totalBooking;
  final int totalReviews;
  final int totalReservation;
  final List<BookingHistoryModel> recentBookings;

  const DashboardStats({
    this.totalBooking = 0,
    this.totalReviews = 0,
    this.totalReservation = 0,
    this.recentBookings = const [],
  });

  factory DashboardStats.fromJson(
    Map<String, dynamic> dataJson, {
    List<dynamic>? recentBookingJson,
  }) =>
      DashboardStats(
        totalBooking: (dataJson['total_booking'] as num?)?.toInt() ?? 0,
        totalReviews: (dataJson['total_reviews'] as num?)?.toInt() ?? 0,
        totalReservation:
            (dataJson['total_reservation'] as num?)?.toInt() ?? 0,
        recentBookings: recentBookingJson == null
            ? []
            : recentBookingJson
                .map((e) => BookingHistoryModel.fromJson(e))
                .toList(),
      );
}

Profile profileFromJson(String str) => Profile.fromJson(json.decode(str));

String profileToJson(Profile data) => json.encode(data.toJson());

class Profile {
    String? fullName;
    String? email;
    String? phone;
    String? gender;

    Profile({
        this.fullName,
        this.email,
        this.phone,
        this.gender,
    });

    factory Profile.fromJson(Map<String, dynamic> json) => Profile(
        fullName: json["full_name"],
        email: json["email"],
        phone: json["phone"],
        gender: json["gender"],
    );

    Map<String, dynamic> toJson() => {
        "full_name": fullName,
        "email": email,
        "phone": phone,
        "gender": gender,
    };
}
