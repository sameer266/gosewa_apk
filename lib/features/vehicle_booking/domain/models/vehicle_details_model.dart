import 'dart:convert';
import 'package:gosewabooking/config/constants/api_config.dart';

List<VehicleDetailsModel> vehicleDetailsModelListFromJson(String str) =>
    List<VehicleDetailsModel>.from(
        json.decode(str).map((x) => VehicleDetailsModel.fromJson(x)));

String vehicleDetailsModelListToJson(List<VehicleDetailsModel> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

VehicleDetailsModel vehicleDetailsModelFromJson(String str) =>
    VehicleDetailsModel.fromJson(json.decode(str));

String vehicleDetailsModelToJson(VehicleDetailsModel data) =>
    json.encode(data.toJson());

class VehicleDetailsModel {
  int id;
  String? name;
  String? type;
  String? vechicleNumber;
  String? vechicleModel;
  String? image;
  String? color;
  String? driver;
  String? staff;
  int? totalSeats;
  double? price;
  String? source;
  String? fuelType;
  String? priceRange;

  VehicleDetailsModel({
    required this.id,
    this.name,
    this.type,
    this.vechicleNumber,
    this.vechicleModel,
    this.image,
    this.color,
    this.driver,
    this.staff,
    this.totalSeats,
    this.price,
    this.source,
    this.fuelType,
    this.priceRange
  });

  factory VehicleDetailsModel.fromJson(Map<String, dynamic> json) {
    String? rawImage = json["image"];
    // Backend returns relative path e.g. /media/vehicle-img/abc.jpg
    // Prepend baseUrl to build the full URL for Flutter to load
    if (rawImage != null && rawImage.isNotEmpty) {
      rawImage = ApiConfig.baseUrl + rawImage;
    }
    return VehicleDetailsModel(
      id: json["id"],
      name: json["name"],
      type: json["type"],
      vechicleNumber: json["vechicle_number"],
      vechicleModel: json["vechicle_model"],
      image: rawImage,
      color: json["color"],
      driver: json["driver"],
      staff: json["staff"],
      totalSeats: json["total_seats"],
      price: json["price"],
      source: json["source"],
      fuelType: json["fuel_type"],
      priceRange: json["price_range"],
    );
  }

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "type": type,
        "vechicle_number": vechicleNumber,
        "vechicle_model": vechicleModel,
        "image": image,
        "color": color,
        "driver": driver,
        "staff": staff,
        "total_seats": totalSeats,
        "price": price,
        "source": source,
        "fuel_type":fuelType,
        "price_range":priceRange
      };
}
