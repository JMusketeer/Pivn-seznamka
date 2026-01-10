import 'package:equatable/equatable.dart';
import '../../data/models/auth_models.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();
  
  @override
  List<Object?> get props => [];
}

class RegisterRequested extends AuthEvent {
  final RegisterRequest request;
  
  const RegisterRequested(this.request);
  
  @override
  List<Object?> get props => [request];
}

class VerifyCodeRequested extends AuthEvent {
  final String email;
  final String code;
  
  const VerifyCodeRequested({required this.email, required this.code});
  
  @override
  List<Object?> get props => [email, code];
}

class LogoutRequested extends AuthEvent {}

class CheckAuthStatusRequested extends AuthEvent {}

class ResendCodeRequested extends AuthEvent {
  final String email;
  
  const ResendCodeRequested(this.email);
  
  @override
  List<Object?> get props => [email];
}

