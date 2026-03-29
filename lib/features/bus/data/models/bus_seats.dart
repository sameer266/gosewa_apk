import 'dart:convert';

BusSeatsDetailsModel busSeatsDetailsFromJson(String str) => BusSeatsDetailsModel.fromJson(json.decode(str));

String busSeatsDetailsToJson(BusSeatsDetailsModel data) => json.encode(data.toJson());

class BusSeatsDetailsModel {
    bool? success;
    BusSchedule? busSchedule;
    SeatLayout? layout;

    BusSeatsDetailsModel({
        this.success,
       this.busSchedule,
        this.layout,
    });

    factory BusSeatsDetailsModel.fromJson(Map<String, dynamic> json) => BusSeatsDetailsModel(
        success: json["success"],
        busSchedule: json["bus_schedule"] == null ? null : BusSchedule.fromJson(json["bus_schedule"]),
        layout: json["layout"] == null ? null : SeatLayout.fromJson(json["layout"]),
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "bus_schedule": busSchedule?.toJson(),
        "layout": layout?.toJson(),
    };

    /// Returns a copy of this model with the layout_data replaced by [newLayoutData].
    /// Used by the SSE bloc handler to patch the seat map without a full re-fetch.
    BusSeatsDetailsModel copyWithLayout(List<dynamic> newLayoutData) {
        final updatedLayout = layout == null
            ? SeatLayout(
                layoutData: List<List<dynamic>>.from(
                    newLayoutData.map((r) => List<dynamic>.from(r)),
                ),
              )
            : SeatLayout(
                id: layout!.id,
                bus: layout!.bus,
                rows: layout!.rows,
                column: layout!.column,
                aisleColumn: layout!.aisleColumn,
                layoutData: List<List<dynamic>>.from(
                    newLayoutData.map((r) => List<dynamic>.from(r)),
                ),
              );
        return BusSeatsDetailsModel(
            success: success,
            busSchedule: busSchedule,
            layout: updatedLayout,
        );
    }
}

class BusSchedule {
    int? id;
    Bus? bus;
    Route? route;
    DateTime? departureTime;
    DateTime? arrivalTime;
    DateTime? date;
    String? price;
    int? availableSeats;

    BusSchedule({
        this.id,
        this.bus,
        this.route,
        this.departureTime,
        this.arrivalTime,
        this.date,
        this.price,
        this.availableSeats,
    });

    factory BusSchedule.fromJson(Map<String, dynamic> json) => BusSchedule(
        id: json["id"],
        bus: json["bus"] == null ? null : Bus.fromJson(json["bus"]),
        route: json["route"] == null ? null : Route.fromJson(json["route"]),
        departureTime: json["departure_time"] == null ? null : DateTime.parse(json["departure_time"]),
        arrivalTime: json["arrival_time"] == null ? null : DateTime.parse(json["arrival_time"]),
        date: json["date"] == null ? null : DateTime.parse(json["date"]),
        price: json["price"],
        availableSeats: json["available_seats"],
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
    };
}

class Bus {
    int? id;
    String? busNumber;
    String? busType;
    int? totalSeats;
    int? availableSeats;
    List<BusFeature>? features;
    String? busImage;
    Route? route;

    Bus({
        this.id,
        this.busNumber,
        this.busType,
        this.totalSeats,
        this.availableSeats,
        this.features,
        this.busImage,
        this.route,
    });

    factory Bus.fromJson(Map<String, dynamic> json) => Bus(
        id: json["id"],
        busNumber: json["bus_number"],
        busType: json["bus_type"],
        totalSeats: json["total_seats"],
        availableSeats: json["available_seats"],
        features: json["features"] == null ? [] : List<BusFeature>.from(json["features"]!.map((x) => BusFeature.fromJson(x))),
        busImage: json["bus_image"],
        route: json["route"] == null ? null : Route.fromJson(json["route"]),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "bus_number": busNumber,
        "bus_type": busType,
        "total_seats": totalSeats,
        "available_seats": availableSeats,
        "features": features == null ? [] : List<dynamic>.from(features!.map((x) => x.toJson())),
        "bus_image": busImage,
        "route": route?.toJson(),
    };
}

class Route {
    int? id;
    String? source;
    String? destination;
    String? distance;
    int? estimatedTime;
    List<String>? subRoutes;

    Route({
        this.id,
        this.source,
        this.destination,
        this.distance,
        this.estimatedTime,
        this.subRoutes,
    });

    factory Route.fromJson(Map<String, dynamic> json) => Route(
        id: json["id"],
        source: json["source"],
        destination: json["destination"],
        distance: json["distance"],
        estimatedTime: json["estimated_time"],
        subRoutes: json["sub_routes"] == null
            ? []
            : List<String>.from(json["sub_routes"].map((x) => x.toString())),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "source": source,
        "destination": destination,
        "distance": distance,
        "estimated_time": estimatedTime,
        "sub_routes": subRoutes ?? [],
    };
}

class SeatLayout {
    int? id;
    Bus? bus;
    int? rows;
    int? column;
    int? aisleColumn;
    List<List<dynamic>>? layoutData;

    SeatLayout({
        this.id,
        this.bus,
        this.rows,
        this.column,
        this.aisleColumn,
        this.layoutData,
    });

    factory SeatLayout.fromJson(Map<String, dynamic> json) => SeatLayout(
        id: json["id"],
        bus: json["bus"] == null ? null : Bus.fromJson(json["bus"]),
        rows: json["rows"],
        column: json["column"],
        aisleColumn: json["aisle_column"],
        layoutData: json["layout_data"] == null ? [] : List<List<dynamic>>.from(json["layout_data"]!.map((x) => List<dynamic>.from(x.map((x) => x)))),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "bus": bus?.toJson(),
        "rows": rows,
        "column": column,
        "aisle_column": aisleColumn,
        "layout_data": layoutData == null ? [] : List<dynamic>.from(layoutData!.map((x) => List<dynamic>.from(x.map((x) => x)))),
    };
}

class LayoutClass {
    String? seat;
    dynamic status;

    LayoutClass({
        this.seat,
        this.status,
    });

    factory LayoutClass.fromJson(Map<String, dynamic> json) => LayoutClass(
        seat: json["seat"],
        status: json["status"],
    );

    Map<String, dynamic> toJson() => {
        "seat": seat,
        "status": status,
    };
}

class BusFeature {
    String? name;
    String? icon;

    BusFeature({this.name, this.icon});

    factory BusFeature.fromJson(dynamic json) {
        if (json == null) return BusFeature();
        if (json is String) return BusFeature(name: json);
        if (json is Map<String, dynamic>) return BusFeature(name: json['name'], icon: json['icon']);
        return BusFeature();
    }

    Map<String, dynamic> toJson() => {
        'name': name,
        'icon': icon,
    };
}