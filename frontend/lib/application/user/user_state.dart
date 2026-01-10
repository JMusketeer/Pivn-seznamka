import 'package:equatable/equatable.dart';
import '../../data/models/user_models.dart';

abstract class UserState extends Equatable {
  const UserState();
  
  @override
  List<Object?> get props => [];
}

class UserInitial extends UserState {}

class UserLoading extends UserState {}

class UserLoaded extends UserState {
  final UserWithGender user;
  
  const UserLoaded(this.user);
  
  @override
  List<Object?> get props => [user];
}

class UserUpdated extends UserState {
  final UserWithGender user;
  
  const UserUpdated(this.user);
  
  @override
  List<Object?> get props => [user];
}

class GendersLoaded extends UserState {
  final List<Gender> genders;
  
  const GendersLoaded(this.genders);
  
  @override
  List<Object?> get props => [genders];
}

class UserError extends UserState {
  final String message;
  
  const UserError(this.message);
  
  @override
  List<Object?> get props => [message];
}

