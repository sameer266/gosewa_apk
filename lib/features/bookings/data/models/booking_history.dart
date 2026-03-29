import 'dart:convert';

List<BookingHistoryModel> bookingHistoryListFromJson(String str) =>
    List<BookingHistoryModel>.from(
        json.decode(str).map((x) => BookingHistoryModel.fromJson(x)));

String bookingHistoryListToJson(List<BookingHistoryModel> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class BookingHistoryModel {
  int? id;
  int? user;
  Bus? bus;         // nested bus object from serializer
  Schedule? schedule;
  List<String>? seat;
  String? boardingPoint;
  String? bookingStatus;
  DateTime? bookedAt;

  BookingHistoryModel({
    this.id,
    this.user,
    this.bus,
    this.schedule,
    this.seat,
    this.boardingPoint,
    this.bookingStatus,
    this.bookedAt,
  });

  factory BookingHistoryModel.fromJson(Map<String, dynamic> json) =>
      BookingHistoryModel(
        id: json["id"],
        user: json["user"],
        bus: json["bus"] == null
            ? null
            : (json["bus"] is int
                ? null // ignore plain int — bus is already inside schedule
                : Bus.fromJson(json["bus"] as Map<String, dynamic>)),
        schedule: json["schedule"] == null
            ? null
            : Schedule.fromJson(json["schedule"]),
        seat: json["seat"] == null
            ? []
            : List<String>.from(json["seat"].map((x) => x.toString())),
        boardingPoint: json["boarding_point"],
        bookingStatus: json["booking_status"],
        bookedAt: json["booked_at"] == null
            ? null
            : DateTime.parse(json["booked_at"]),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "user": user,
        "bus": bus?.toJson(),
        "schedule": schedule?.toJson(),
        "seat": seat == null ? [] : List<dynamic>.from(seat!.map((x) => x)),
        "boarding_point": boardingPoint,
        "booking_status": bookingStatus,
        "booked_at": bookedAt?.toIso8601String(),
      };
}

// ──────────────────────────────────────────────
// Schedule  (now includes nested bus + route + status)
// ──────────────────────────────────────────────
class Schedule {
  int? id;
  Bus? bus;
  Route? route;
  DateTime? departureTime;
  DateTime? arrivalTime;
  DateTime? date;
  String? price;
  int? availableSeats;
  String? status;       // "upcoming" | "ongoing" | "finished"
  dynamic transportationCompany;

  Schedule({
    this.id,
    this.bus,
    this.route,
    this.departureTime,
    this.arrivalTime,
    this.date,
    this.price,
    this.availableSeats,
    this.status,
    this.transportationCompany,
  });

  factory Schedule.fromJson(Map<String, dynamic> json) => Schedule(
        id: json["id"],
        bus: json["bus"] == null
            ? null
            : (json["bus"] is Map<String, dynamic>
                ? Bus.fromJson(json["bus"])
                : null),
        route: json["route"] == null
            ? null
            : (json["route"] is Map<String, dynamic>
                ? Route.fromJson(json["route"])
                : null),
        departureTime: json["departure_time"] == null
            ? null
            : DateTime.parse(json["departure_time"]),
        arrivalTime: json["arrival_time"] == null
            ? null
            : DateTime.parse(json["arrival_time"]),
        date: json["date"] == null ? null : DateTime.parse(json["date"]),
        price: json["price"]?.toString(),
        availableSeats: json["available_seats"],
        status: json["status"],
        transportationCompany: json["transportation_company"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "bus": bus?.toJson(),
        "route": route?.toJson(),
        "departure_time": departureTime?.toIso8601String(),
        "arrival_time": arrivalTime?.toIso8601String(),
        "date": date?.toIso8601String(),
        "price": price,
        "available_seats": availableSeats,
        "status": status,
        "transportation_company": transportationCompany,
      };
}

// ──────────────────────────────────────────────
// Bus
// ──────────────────────────────────────────────
class Bus {
  int? id;
  String? busNumber;
  String? busType;
  int? totalSeats;
  List<BusFeature>? features;
  String? busImage;

  Bus({
    this.id,
    this.busNumber,
    this.busType,
    this.totalSeats,
    this.features,
    this.busImage,
  });

  factory Bus.fromJson(Map<String, dynamic> json) => Bus(
        id: json["id"],
        busNumber: json["bus_number"],
        busType: json["bus_type"],
        totalSeats: json["total_seats"],
        features: json["features"] == null
            ? []
            : List<BusFeature>.from(
                json["features"].map((x) => BusFeature.fromJson(x))),
        busImage: json["bus_image"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "bus_number": busNumber,
        "bus_type": busType,
        "total_seats": totalSeats,
        "features": features == null
            ? []
            : List<dynamic>.from(features!.map((x) => x.toJson())),
        "bus_image": busImage,
      };
}

// ──────────────────────────────────────────────
// BusFeature
// ──────────────────────────────────────────────
class BusFeature {
  String? name;
  String? icon;

  BusFeature({this.name, this.icon});

  factory BusFeature.fromJson(dynamic json) {
    if (json == null) return BusFeature();
    if (json is String) return BusFeature(name: json);
    if (json is Map<String, dynamic>) {
      return BusFeature(name: json['name'], icon: json['icon']);
    }
    return BusFeature();
  }

  Map<String, dynamic> toJson() => {'name': name, 'icon': icon};
}

// ──────────────────────────────────────────────
// Route
// ──────────────────────────────────────────────
class Route {
  int? id;
  String? source;
  String? image;
  String? destination;
  String? distance;
  int? estimatedTime;

  Route({
    this.id,
    this.source,
    this.image,
    this.destination,
    this.distance,
    this.estimatedTime,
  });

  factory Route.fromJson(Map<String, dynamic> json) => Route(
        id: json["id"],
        source: json["source"],
        image: json["image"],
        destination: json["destination"],
        distance: json["distance"],
        estimatedTime: json["estimated_time"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "source": source,
        "image": image,
        "destination": destination,
        "distance": distance,
        "estimated_time": estimatedTime,
      };
}
