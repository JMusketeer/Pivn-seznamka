import 'package:equatable/equatable.dart';
import '../../data/models/auth_models.dart';

abstract class AuthState extends Equatable {
  const AuthState();
  
  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class AuthUnauthenticated extends AuthState {}

class AuthCodeSent extends AuthState {
  final String email;
  
  const AuthCodeSent(this.email);
  
  @override
  List<Object?> get props => [email];
}

class AuthAuthenticated extends AuthState {
  final User user;
  final bool isFirstLogin; // true pouze při prvním přihlášení (po verify), false při checkAuthStatus
  
  const AuthAuthenticated(this.user, {this.isFirstLogin = false});
  
  @override
  List<Object?> get props => [user, isFirstLogin];
}

class AuthError extends AuthState {
  final String message;
  
  const AuthError(this.message);
  
  @override
  List<Object?> get props => [message];
}

