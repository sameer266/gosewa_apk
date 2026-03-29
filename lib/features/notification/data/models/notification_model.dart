import 'dart:convert';

List<NotificationDataModel> notificationDataListFromJson(String str) =>
    List<NotificationDataModel>.from(
        json.decode(str).map((x) => NotificationDataModel.fromJson(x)));

String notificationDataListToJson(List<NotificationDataModel> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class NotificationDataModel {
  int? id;
  String? title;
  String? message;
  bool? isRead;
  DateTime? createdAt;

  NotificationDataModel({
    this.id,
    this.title,
    this.message,
    this.isRead,
    this.createdAt,
  });

  factory NotificationDataModel.fromJson(Map<String, dynamic> json) =>
      NotificationDataModel(
        id:json["id"],
        title: json["title"],
        message: json["message"],
        isRead: json["is_read"],
        createdAt: json["created_at"] == null
            ? null
            : DateTime.parse(json["created_at"]),
      );

  Map<String, dynamic> toJson() => {
    "id":id,
        "title": title,
        "message": message,
        "is_read": isRead,
        "created_at": createdAt?.toIso8601String(),
      };

  NotificationDataModel copyWith({
     int? id,
    String? title,
    String? message,
    bool? isRead,
    DateTime? createdAt,
  }) {
    return NotificationDataModel(
      id:  id ??this.id ,
      title: title ?? this.title,
      message: message ?? this.message,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
