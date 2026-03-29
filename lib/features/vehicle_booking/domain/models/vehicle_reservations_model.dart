import 'dart:convert';
import 'package:gosewabooking/config/constants/api_config.dart';

List<VehicleReservationModel> vehicleReservationModelFromJson(String str) => List<VehicleReservationModel>.from(json.decode(str).map((x) => VehicleReservationModel.fromJson(x)));

String vehicleReservationModelToJson(List<VehicleReservationModel> data) => json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class VehicleReservationModel {
    int? id;
    String? typeName;
    String? image;
    String? vechicleNumber;
    double? price;
    String? status;
    String? source;
    String? destination;
    DateTime? startDate;
    DateTime? endDate;
    int? date;
    String? agreedPrice;
    DateTime? createdAt;
    int? user;
    int? busReserve;

    VehicleReservationModel({
        this.id,
        this.typeName,
        this.image,
        this.vechicleNumber,
        this.price,
        this.status,
        this.source,
        this.destination,
        this.startDate,
        this.endDate,
        this.date,
        this.agreedPrice,
        this.createdAt,
        this.user,
        this.busReserve,
    });

    factory VehicleReservationModel.fromJson(Map<String, dynamic> json) {
        String? rawImage = json["image"];
        if (rawImage != null && rawImage.isNotEmpty) {
            rawImage = ApiConfig.baseUrl + rawImage;
        }
        return VehicleReservationModel(
        id: json["id"],
        typeName: json["type_name"],
        image: rawImage,
        vechicleNumber: json["vechicle_number"],
        price: json["price"],
        status: json["status"],
        source: json["source"],
        destination: json["destination"],
        startDate: json["start_date"] == null ? null : DateTime.parse(json["start_date"]),
        endDate: json["end_date"] == null ? null : DateTime.parse(json["end_date"]),
        date: json["date"],
        agreedPrice: json["agreed_price"],
        createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
        user: json["user"],
        busReserve: json["bus_reserve"],
        );
    }

    Map<String, dynamic> toJson() => {
        "id": id,
        "type_name": typeName,
        "image": image,
        "vechicle_number": vechicleNumber,
        "price": price,
        "status": status,
        "source": source,
        "destination": destination,
        "start_date": "${startDate!.year.toString().padLeft(4, '0')}-${startDate!.month.toString().padLeft(2, '0')}-${startDate!.day.toString().padLeft(2, '0')}",
        "end_date": "${endDate!.year.toString().padLeft(4, '0')}-${endDate!.month.toString().padLeft(2, '0')}-${endDate!.day.toString().padLeft(2, '0')}",
        "date": date,
        "agreed_price": agreedPrice,
        "created_at": createdAt?.toIso8601String(),
        "user": user,
        "bus_reserve": busReserve,
    };
}
