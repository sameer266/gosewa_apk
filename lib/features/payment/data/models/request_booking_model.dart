import 'dart:convert';

BookSeatRequestModel bookSeatRequestModelFromJson(String str) =>
    BookSeatRequestModel.fromJson(json.decode(str));

String bookSeatRequestModelToJson(BookSeatRequestModel data) =>
    json.encode(data.toJson());

class BookSeatRequestModel {
  List<String>? seats;
  String? scheduleId;
  String? passengerName;
  String? passengerPhone;
  String? boardingPoint;

  BookSeatRequestModel({
    this.seats,
    this.scheduleId,
    this.passengerName,
    this.passengerPhone,
    this.boardingPoint,
  });

  factory BookSeatRequestModel.fromJson(Map<String, dynamic> json) =>
      BookSeatRequestModel(
        seats: json["seat"] == null
            ? []
            : List<String>.from(json["seat"]!.map((x) => x)),
        scheduleId: json["schedule_id"],
        passengerName: json["passenger_name"],
        passengerPhone: json["passenger_phone"],
        boardingPoint: json["boarding_point"],
      );

  Map<String, dynamic> toJson() => {
        "seat": seats == null ? [] : List<dynamic>.from(seats!.map((x) => x)),
        "schedule_id": scheduleId,
        "passenger_name": passengerName ?? '',
        "passenger_phone": passengerPhone ?? '',
        "boarding_point": boardingPoint ?? '',
      };
}
