class LoginRequestModel {
  final String phone;
  final String password;

  LoginRequestModel({
    required this.phone,
    required this.password,
  });

  // Method to convert LoginRequestModel to a Map (useful for sending the request as JSON)
  Map<String, dynamic> toJson() {
    return {
      'phone': phone,
      'password': password,
    };
  }

  // Factory method to create an instance from a JSON object (if needed)
  factory LoginRequestModel.fromJson(Map<String, dynamic> json) {
    return LoginRequestModel(
      phone: json['phone'],
      password: json['password'],
    );
  }
}
