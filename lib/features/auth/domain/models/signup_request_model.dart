class SignUpRequestModel {
  final String phone;
  final String fullName;
  final String email;

  SignUpRequestModel({
    required this.phone,
    required this.fullName,
    required this.email,
  });

  Map<String, dynamic> toJson() {
    return {
      'phone': phone,
      'full_name': fullName,
      'email': email,
    };
  }

  factory SignUpRequestModel.fromJson(Map<String, dynamic> json) {
    return SignUpRequestModel(
      phone: json['phone'],
      fullName: json['full_name'],
      email: json['email'] ?? '',
    );
  }
}

class OTPVerifyRequestModel {
  final String phone;
  final String otp;

  OTPVerifyRequestModel({
    required this.phone,
    required this.otp,
  });

  Map<String, dynamic> toJson() {
    return {
      'phone': phone,
      'otp': otp,
    };
  }

  factory OTPVerifyRequestModel.fromJson(Map<String, dynamic> json) {
    return OTPVerifyRequestModel(phone: json['phone'], otp: json['otp']);
  }
}
