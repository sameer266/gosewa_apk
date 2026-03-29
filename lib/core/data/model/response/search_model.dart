import 'dart:convert';

SearchBusesModel searchBusesModelFromJson(String str) =>
    SearchBusesModel.fromJson(json.decode(str));

String searchBusesModelToJson(SearchBusesModel data) =>
    json.encode(data.toJson());

class SearchBusesModel {
  String? source;
  String? destination;
  DateTime? departureDate;

  SearchBusesModel({
    this.source,
    this.destination,
    this.departureDate,
  });

  factory SearchBusesModel.fromJson(Map<String, dynamic> json) =>
      SearchBusesModel(
        source: json["source"],
        destination: json["destination"],
        departureDate: json["departure_time"],
      );

  Map<String, dynamic> toJson() => {
        "source": source,
        "destination": destination,
        "departure_time": departureDate,
      };
}
