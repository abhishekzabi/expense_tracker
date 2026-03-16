import 'package:equatable/equatable.dart';

abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class AuthOtpSent extends AuthState {
  final String phone;
  final String otp;
  final bool userExists;
  final String? nickname;

  const AuthOtpSent({
    required this.phone,
    required this.otp,
    required this.userExists,
    this.nickname,
  });

  @override
  List<Object?> get props => [phone, otp, userExists, nickname];
}

class AuthOtpVerified extends AuthState {
  final String token;
  final String nickname;

  const AuthOtpVerified({
    required this.token,
    required this.nickname,
  });

  @override
  List<Object?> get props => [token, nickname];
}

class AuthAuthenticated extends AuthState {
  final String token;
  final String nickname;

  const AuthAuthenticated({
    required this.token,
    required this.nickname,
  });

  @override
  List<Object?> get props => [token, nickname];
}

class AuthUnauthenticated extends AuthState {}

class AuthError extends AuthState {
  final String message;

  const AuthError(this.message);

  @override
  List<Object> get props => [message];
}

