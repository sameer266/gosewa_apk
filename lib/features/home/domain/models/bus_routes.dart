import 'dart:convert';
import 'package:gosewabooking/config/constants/api_config.dart';

List<AllRoutesModel> allRoutesModelFromJson(String str) {
  final decoded = json.decode(str);

  // decoded may be a List of Maps (route objects) or a List of Strings
  if (decoded is List) {
    return List<AllRoutesModel>.from(
      decoded.map((x) => AllRoutesModel.fromJson(x)),
    );
  }

  // If unexpected shape, return empty list rather than throw
  return <AllRoutesModel>[];
}

String allRoutesModelToJson(List<AllRoutesModel> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class AllRoutesModel {
  int? id;
  String? source;
  String? destination;
  String? distance;
  int? estimatedTime;
  bool? isAvailable;

  AllRoutesModel(
      {this.id,
      this.source,
      this.destination,
      this.distance,
      this.estimatedTime,
      this.isAvailable});

  /// Accepts both Map and String. When API returns a String (eg. list of
  /// unique locations) we treat the value as the `source` and leave other
  /// fields null. This makes parsing robust for endpoints that sometimes
  /// return simple location lists.
  factory AllRoutesModel.fromJson(dynamic json) {
    if (json is String) {
      return AllRoutesModel(
        source: json,
      );
    } else if (json is Map<String, dynamic>) {
      return AllRoutesModel(
        id: json["id"],
        source: json["source"],
        destination: json["destination"],
        distance: json["distance"],
        estimatedTime: json["estimated_time"],
        isAvailable: json["isAvailable"],
      );
    }

    // Fallback empty model if we get something unexpected
    return AllRoutesModel();
  }

  Map<String, dynamic> toJson() => {
        "id": id,
        "source": source,
        "destination": destination,
        "distance": distance,
        "estimated_time": estimatedTime,
        "isAvailable": isAvailable,
      };
}

List<PopularRoutesModel> popularRoutesModelFromJson(String str) =>
    List<PopularRoutesModel>.from(
        json.decode(str).map((x) => PopularRoutesModel.fromJson(x)));

String popularRoutesModelToJson(List<PopularRoutesModel> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class PopularRoutesModel {
  int? id;
  String? source;
  String? destination;
  int? routeCount;
  String? image;

  PopularRoutesModel({
    this.id,
    this.source,
    this.destination,
    this.routeCount,
    this.image
  });

  factory PopularRoutesModel.fromJson(Map<String, dynamic> json) {
    String? rawImage = json["image"];
    // Backend returns relative path e.g. /media/route-img/abc.jpg
    // Prepend baseUrl to build the full URL for Flutter to load
    if (rawImage != null && rawImage.isNotEmpty) {
      rawImage = ApiConfig.baseUrl + rawImage;
    }
    return PopularRoutesModel(
      id: json["id"],
      source: json["source"],
      destination: json["destination"],
      routeCount: json["route_count"],
      image: rawImage,
    );
  }

  Map<String, dynamic> toJson() => {
        "id": id,
        "source": source,
        "destination": destination,
        "route_count": routeCount,
        "image":image
      };
}
