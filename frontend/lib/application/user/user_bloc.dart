import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/user_repository.dart';
import 'user_event.dart';
import 'user_state.dart';

class UserBloc extends Bloc<UserEvent, UserState> {
  final UserRepository userRepository;
  
  UserBloc({required this.userRepository}) : super(UserInitial()) {
    on<LoadCurrentUserRequested>(_onLoadCurrentUserRequested);
    on<UpdateProfileRequested>(_onUpdateProfileRequested);
    on<LoadGendersRequested>(_onLoadGendersRequested);
  }
  
  Future<void> _onLoadCurrentUserRequested(
    LoadCurrentUserRequested event,
    Emitter<UserState> emit,
  ) async {
    emit(UserLoading());
    try {
      final user = await userRepository.getCurrentUser();
      emit(UserLoaded(user));
    } catch (e) {
      emit(UserError(_extractErrorMessage(e)));
    }
  }
  
  Future<void> _onUpdateProfileRequested(
    UpdateProfileRequested event,
    Emitter<UserState> emit,
  ) async {
    emit(UserLoading());
    try {
      final user = await userRepository.updateProfile(event.request);
      emit(UserUpdated(user));
    } catch (e) {
      emit(UserError(_extractErrorMessage(e)));
    }
  }
  
  Future<void> _onLoadGendersRequested(
    LoadGendersRequested event,
    Emitter<UserState> emit,
  ) async {
    try {
      final genders = await userRepository.getGenders();
      emit(GendersLoaded(genders));
    } catch (e) {
      emit(UserError(_extractErrorMessage(e)));
    }
  }
  
  String _extractErrorMessage(dynamic error) {
    final errorString = error.toString();
    return errorString
        .replaceFirst('ServerException: ', '')
        .replaceFirst('NetworkException: ', '');
  }
}

