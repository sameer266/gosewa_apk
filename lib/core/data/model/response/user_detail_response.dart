import 'dart:convert';

UserDataModel userDataModelFromJson(String str) => UserDataModel.fromJson(json.decode(str));

String userDataModelToJson(UserDataModel data) => json.encode(data.toJson());

class UserDataModel {
    String? fullName;
    String? phone;
    String? email;
    String? gender;

    UserDataModel({
        this.fullName,
        this.phone,
        this.email,
        this.gender,
    });

    factory UserDataModel.fromJson(Map<String, dynamic> json) => UserDataModel(
        fullName: json["full_name"],
        phone: json["phone"],
        email: json["email"],
        gender: json["gender"],
    );

    Map<String, dynamic> toJson() => {
        "full_name": fullName,
        "phone": phone,
        "email": email,
        "gender": gender,
    };
}
