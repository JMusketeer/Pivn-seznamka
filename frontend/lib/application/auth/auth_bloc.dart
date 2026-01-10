import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../data/models/auth_models.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository authRepository;
  
  AuthBloc({required this.authRepository}) : super(AuthInitial()) {
    on<RegisterRequested>(_onRegisterRequested);
    on<VerifyCodeRequested>(_onVerifyCodeRequested);
    on<LogoutRequested>(_onLogoutRequested);
    on<CheckAuthStatusRequested>(_onCheckAuthStatusRequested);
    on<ResendCodeRequested>(_onResendCodeRequested);
  }
  
  Future<void> _onRegisterRequested(
    RegisterRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      await authRepository.register(event.request);
      emit(AuthCodeSent(event.request.email));
    } catch (e) {
      emit(AuthError(_extractErrorMessage(e)));
    }
  }
  
  Future<void> _onVerifyCodeRequested(
    VerifyCodeRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      final user = await authRepository.verify(event.email, event.code);
      emit(AuthAuthenticated(user, isFirstLogin: true)); // První přihlášení
    } catch (e) {
      emit(AuthError(_extractErrorMessage(e)));
    }
  }
  
  Future<void> _onLogoutRequested(
    LogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    await authRepository.logout();
    emit(AuthUnauthenticated());
  }
  
  Future<void> _onCheckAuthStatusRequested(
    CheckAuthStatusRequested event,
    Emitter<AuthState> emit,
  ) async {
    final token = await authRepository.getToken();
    final user = await authRepository.getUser();
    
    if (token != null && user != null) {
      emit(AuthAuthenticated(user, isFirstLogin: false)); // Znovu otevření aplikace
    } else {
      emit(AuthUnauthenticated());
    }
  }
  
  Future<void> _onResendCodeRequested(
    ResendCodeRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      // Pro resend používáme register endpoint s pouze emailem
      final request = RegisterRequest(email: event.email);
      await authRepository.register(request);
      emit(AuthCodeSent(event.email));
    } catch (e) {
      emit(AuthError(_extractErrorMessage(e)));
    }
  }
  
  String _extractErrorMessage(dynamic error) {
    final errorString = error.toString();
    return errorString
        .replaceFirst('ServerException: ', '')
        .replaceFirst('NetworkException: ', '');
  }
}

