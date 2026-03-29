part of 'auth_bloc.dart';

sealed class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object> get props => [];
}

final class LogOutRequested extends AuthEvent {
 

  const LogOutRequested ();
}

final class SignUpRequested extends AuthEvent {
  final SignUpRequestModel signUpRequest;
  const SignUpRequested({
    required this.signUpRequest
  });
}


final class OTPVerificationRequested extends AuthEvent {
  final OTPVerifyRequestModel otpVerifyRequest;
  const OTPVerificationRequested ({
    required this.otpVerifyRequest
  });
}

final class PasswordSetRequested extends AuthEvent {
  final String  password;
  const PasswordSetRequested ({
    required this.password
  });
}


final class LoginRequested extends AuthEvent {
  final LoginRequestModel loginRequest;

  const LoginRequested({
    required this.loginRequest
  });
}



final class CheckUserRequested extends AuthEvent {
  

  const CheckUserRequested();
}

final class ForgotPassRequested extends AuthEvent {
  final String email;
  const ForgotPassRequested({
    required this.email
  });
}



final class ForgotPassOTPVerificationRequested extends AuthEvent {
  final OTPVerifyRequestModel otpVerifyRequest;
  const ForgotPassOTPVerificationRequested ({
    required this.otpVerifyRequest
  });
}

final class ForgotPassPasswordSetRequested extends AuthEvent {
  final String  password;
  const ForgotPassPasswordSetRequested ({
    required this.password
  });
}
