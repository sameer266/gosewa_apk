import 'dart:convert';
import 'package:gosewabooking/config/constants/api_config.dart';

List<VehicleTypeModel> vehicleTypeListFromJson(String str) => List<VehicleTypeModel>.from(json.decode(str).map((x) => VehicleTypeModel.fromJson(x)));

String vehicleTypeListToJson(List<VehicleTypeModel> data) => json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class VehicleTypeModel {
    int? id;
    String? typeName;
    String? image;

    VehicleTypeModel({
        this.id,
        this.typeName,
        this.image,
    });

    factory VehicleTypeModel.fromJson(Map<String, dynamic> json) {
        String? rawImage = json["image"];
        // Backend returns relative path e.g. /media/vehicle-img/abc.jpg
        // Prepend baseUrl to build the full URL for Flutter to load
        if (rawImage != null && rawImage.isNotEmpty) {
            rawImage = ApiConfig.baseUrl + rawImage;
        }
        return VehicleTypeModel(
            id: json["id"],
            typeName: json["name"],
            image: rawImage,
        );
    }

    Map<String, dynamic> toJson() => {
        "id": id,
        "name": typeName,
        "image": image,
    };
}
