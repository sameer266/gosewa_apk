// import 'dart:convert';

// RouteBusModel routeBusModelFromJson(String str) =>
//     RouteBusModel.fromJson(json.decode(str));

// String routeBusModelToJson(RouteBusModel data) => json.encode(data.toJson());

// class RouteBusModel {
//   List<BusData>? data;
//   String? source;
//   String? destination;
//   DateTime departureDate;

//   RouteBusModel({
//     this.data,
//     this.source,
//     this.destination,
//     required this.departureDate,
//   });

//   factory RouteBusModel.fromJson(Map<String, dynamic> json) => RouteBusModel(
//         data: json["data"] == null
//             ? []
//             : List<BusData>.from(json["data"]!.map((x) => BusData.fromJson(x))),
//         source: json["source"],
//         destination: json["destination"],
//         departureDate: DateTime.parse(json["departure_date"]),
//       );

//   Map<String, dynamic> toJson() => {
//         "data": data == null
//             ? []
//             : List<dynamic>.from(data!.map((x) => x.toJson())),
//         "source": source,
//         "destination": destination,
//         "departure_date":
//             "${departureDate.year.toString().padLeft(4, '0')}-${departureDate.month.toString().padLeft(2, '0')}-${departureDate.day.toString().padLeft(2, '0')}",
//       };
// }

// class BusData {
//   int? id;
//   Bus? bus;
//   Route? route;
//   // int? availableSeats;
//   DateTime? departureTime;
//   DateTime? arrivalTime;
//   DateTime? date;
//   String? price;

//   BusData({
//     this.id,
//     this.bus,
//     this.route,
//   //  this.availableSeats,
//     this.departureTime,
//     this.arrivalTime,
//     this.date,
//     this.price,
//   });

//   factory BusData.fromJson(Map<String, dynamic> json) => BusData(
//         id: json["id"],
//         bus: json["bus"] == null ? null : Bus.fromJson(json["bus"]),
//         route: json["route"] == null ? null : Route.fromJson(json["route"]),
//         //availableSeats: json["available_seats"],
//         departureTime: json["departure_time"] == null
//             ? null
//             : DateTime.parse(json["departure_time"]),
//         arrivalTime: json["arrival_time"] == null
//             ? null
//             : DateTime.parse(json["arrival_time"]),
//         date: json["date"] == null ? null : DateTime.parse(json["date"]),
//         price: json["price"],
//       );

//   Map<String, dynamic> toJson() => {
//         "id": id,
//        // "available_seats": availableSeats,
//         "bus": bus?.toJson(),
//         "route": route?.toJson(),
//         "departure_time": departureTime?.toIso8601String(),
//         "arrival_time": arrivalTime?.toIso8601String(),
//         "date": date?.toIso8601String(),
//         "price": price,
//       };
// }

// class Bus {
//   int? id;
//   String? busNumber;
//   String? busType;
//   int? totalSeats;

//   List<String>? features;
//   String? busImage;
//   Route? route;

//   Bus({
//     this.id,
//     this.busNumber,
//     this.busType,
//     this.totalSeats,
//     this.features,
//     this.busImage,
//     this.route,
//   });

//   factory Bus.fromJson(Map<String, dynamic> json) => Bus(
//         id: json["id"],
//         busNumber: json["bus_number"],
//         busType: json["bus_type"],
//         totalSeats: json["total_seats"],
//         features: json["features"] == null
//             ? []
//             : List<String>.from(json["features"]!.map((x) => x)),
//         busImage: json["bus_image"],
//         route: json["route"] == null ? null : Route.fromJson(json["route"]),
//       );

//   Map<String, dynamic> toJson() => {
//         "id": id,
//         "bus_number": busNumber,
//         "bus_type": busType,
//         "total_seats": totalSeats,
//         "features":
//             features == null ? [] : List<dynamic>.from(features!.map((x) => x)),
//         "bus_image": busImage,
//         "route": route?.toJson(),
//       };
// }

// class Route {
//   int? id;
//   String? source;
//   String? destination;
//   String? distance;
//   int? estimatedTime;

//   Route({
//     this.id,
//     this.source,
//     this.destination,
//     this.distance,
//     this.estimatedTime,
//   });

//   factory Route.fromJson(Map<String, dynamic> json) => Route(
//         id: json["id"],
//         source: json["source"],
//         destination: json["destination"],
//         distance: json["distance"],
//         estimatedTime: json["estimated_time"],
//       );

//   Map<String, dynamic> toJson() => {
//         "id": id,
//         "source": source,
//         "destination": destination,
//         "distance": distance,
//         "estimated_time": estimatedTime,
//       };
// }



import 'dart:convert';

RouteBusModel routeBusModelFromJson(String str) => RouteBusModel.fromJson(json.decode(str));

String routeBusModelToJson(RouteBusModel data) => json.encode(data.toJson());

class RouteBusModel {
    bool? success;
    List<BusData>? data;
    String? source;
    String? destination;
    DateTime? departureDate;

    RouteBusModel({
        this.success,
        this.data,
        this.source,
        this.destination,
        this.departureDate,
    });

    factory RouteBusModel.fromJson(Map<String, dynamic> json) => RouteBusModel(
        success: json["success"],
        data: json["data"] == null ? [] : List<BusData>.from(json["data"]!.map((x) => BusData.fromJson(x))),
        source: json["source"],
        destination: json["destination"],
        departureDate: json["departure_date"] == null ? null : DateTime.parse(json["departure_date"]),
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "data": data == null ? [] : List<dynamic>.from(data!.map((x) => x.toJson())),
        "source": source,
        "destination": destination,
        "departure_date": "${departureDate!.year.toString().padLeft(4, '0')}-${departureDate!.month.toString().padLeft(2, '0')}-${departureDate!.day.toString().padLeft(2, '0')}",
    };
}

class BusData {
    int? id;
    Bus? bus;
    int? availableSeats;
    DateTime? departureTime;
    DateTime? arrivalTime;
    DateTime? date;
    String? price;
    String? status;
    dynamic transportationCompany;
    dynamic ticketCounter;
    Route? route;

    BusData({
        this.id,
        this.bus,
        this.availableSeats,
        this.departureTime,
        this.arrivalTime,
        this.date,
        this.price,
        this.status,
        this.transportationCompany,
        this.ticketCounter,
        this.route,
    });

    factory BusData.fromJson(Map<String, dynamic> json) => BusData(
        id: json["id"],
        bus: json["bus"] == null ? null : Bus.fromJson(json["bus"]),
        availableSeats: json["available_seats"],
        departureTime: json["departure_time"] == null ? null : DateTime.parse(json["departure_time"]),
        arrivalTime: json["arrival_time"] == null ? null : DateTime.parse(json["arrival_time"]),
        date: json["date"] == null ? null : DateTime.parse(json["date"]),
        price: json["price"],
        status: json["status"],
        transportationCompany: json["transportation_company"],
        ticketCounter: json["ticket_counter"],
        route: json["route"] == null ? null : Route.fromJson(json["route"]),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "bus": bus?.toJson(),
        "available_seats": availableSeats,
        "departure_time": departureTime?.toIso8601String(),
        "arrival_time": arrivalTime?.toIso8601String(),
        "date": date?.toIso8601String(),
        "price": price,
        "status": status,
        "transportation_company": transportationCompany,
        "ticket_counter": ticketCounter,
        "route": route?.toJson(),
    };
}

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
        features: json["features"] == null ? [] : List<BusFeature>.from(json["features"]!.map((x) => BusFeature.fromJson(x))),
        busImage: json["bus_image"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "bus_number": busNumber,
        "bus_type": busType,
        "total_seats": totalSeats,
        "features": features == null ? [] : List<dynamic>.from(features!.map((x) => x.toJson())),
        "bus_image": busImage,
    };
}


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

        Map<String, dynamic> toJson() => {
            "name": name,
            "icon": icon,
        };
}