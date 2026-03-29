class ValidationModel {
  final bool success;
  final String message;

  ValidationModel({
    required this.success,
    required this.message,
  });
}

 bool isValidPhoneNumber(String phone) {
    final RegExp phoneRegex = RegExp(r'^\d{10}$');
    return phoneRegex.hasMatch(phone);
  }


 bool isPasswordStrong(String password) {
    final RegExp passwordRegex =
        RegExp(r'^(?=.*[0-9])(?=.*[!@#$%^&*])[a-zA-Z0-9!@#$%^&*]{8,}$');
    return passwordRegex.hasMatch(password);
  }

ValidationModel validateLoginData(String phone, String password) {
 
 
  if (phone.isNotEmpty && password.isNotEmpty) {
    if (isValidPhoneNumber(phone)) {
     
        return ValidationModel(
          success: true,
          message: "Success",
        );
     
    }
    return ValidationModel(
      success: false,
      message: "Enter a valid Phone number",
    );
  } else {
    return ValidationModel(
      success: false,
      message: "Fill all the fields",
    );
  }
}

//validation for sign up
ValidationModel validateSignUpData(
  String phone,
  String fullName
) {

  if (phone.isNotEmpty && fullName.isNotEmpty) {
    if (isValidPhoneNumber(phone)) {
      return ValidationModel(
        success: true,
        message: "Success",
      );
    }
    return ValidationModel(
      success: false,
      message: "Enter a valid phone number",
    );
  } else {
    return ValidationModel(
      success: false,
      message: "Fill all the fields",
    );
  }
}

ValidationModel validateSetPasswordData(
  String password,
  String confirmPassword,
) {
 

  if (password.isNotEmpty && confirmPassword.isNotEmpty) {
    if (password == confirmPassword) {
      if (isPasswordStrong(password)) {
        return ValidationModel(
          success: true,
          message: "Success",
        );
      } else {
        return ValidationModel(
          success: false,
          message: "Password needs to be stronger",
        );
      }
    } else {
      return ValidationModel(
        success: false,
        message: "Both password doesnot match",
      );
    }
  } else {
    return ValidationModel(
      success: false,
      message: "Fill all the fields",
    );
  }
}
