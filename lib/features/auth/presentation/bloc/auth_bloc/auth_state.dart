part of 'auth_bloc.dart';

sealed class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object> get props => [];
}

final class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

final class AuthFailure extends AuthState {
  final String message;
  const AuthFailure(this.message);
}

final class LoginLoading extends AuthState {}

final class LoginSuccess extends AuthState {}



class  LoginFailure extends AuthState {
  final String errorMessage;
  const  LoginFailure({required this.errorMessage});
  @override
  List<Object> get props => [errorMessage];
}




final class SignUpLoading extends AuthState {}

final class SignUpOtpVerification extends AuthState {
  final String phone;
  final String email;
  const SignUpOtpVerification({required this.phone, required this.email});
  @override
  List<Object> get props => [phone, email];
}




final class SignUpSavePassword extends AuthState {}

final class SignUpSuccess extends AuthState {}

class SignUpFailure extends AuthState {
  final String errorMessage;
  const SignUpFailure({required this.errorMessage});
  @override
  List<Object> get props => [errorMessage];
}


class OTPFailure extends AuthState {
  final String errorMessage;
  const OTPFailure({required this.errorMessage});
  @override
  List<Object> get props => [errorMessage];
}


class SetPasswordFailure extends AuthState {
  final String errorMessage;
  const SetPasswordFailure({required this.errorMessage});
  @override
  List<Object> get props => [errorMessage];
}



final class ForgotPasswordOTPVerification extends AuthState {
  final String phone;
  final String email;
  const ForgotPasswordOTPVerification({required this.phone, required this.email});
  @override
  List<Object> get props => [phone, email];
}



final class ForgotPasswordSavePassword extends AuthState {}

final class ForgotPasswordSavePasswordSuccess extends AuthState {}

class ForgotPasswordSavePasswordFailure extends AuthState {
  final String errorMessage;
  const ForgotPasswordSavePasswordFailure({required this.errorMessage});
  @override
  List<Object> get props => [errorMessage];
}
