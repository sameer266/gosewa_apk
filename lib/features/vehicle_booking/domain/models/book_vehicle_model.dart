import 'dart:convert';

BookVehicleRequestModel bookVehicleRequestModelFromJson(String str) => BookVehicleRequestModel.fromJson(json.decode(str));

String bookVehicleRequestModelToJson(BookVehicleRequestModel data) => json.encode(data.toJson());

class BookVehicleRequestModel {
    int? vehicleId;
    String? source;
    String? destination;
    int? days;
    String? date;

    BookVehicleRequestModel({
        this.vehicleId,
        this.source,
        this.destination,
        this.days,
        this.date,
    });

    factory BookVehicleRequestModel.fromJson(Map<String, dynamic> json) => BookVehicleRequestModel(
        vehicleId: json["vehicle_id"],
        source: json["source"],
        destination: json["destination"],
        days: json["days"],
        date: json["date"],
    );

    Map<String, dynamic> toJson() => {
        "vehicle_id": vehicleId,
        "source": source,
        "destination": destination,
        "days": days,
        "date": date,
    };
}
