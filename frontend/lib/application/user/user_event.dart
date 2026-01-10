import 'package:equatable/equatable.dart';
import '../../data/models/user_models.dart';

abstract class UserEvent extends Equatable {
  const UserEvent();
  
  @override
  List<Object?> get props => [];
}

class LoadCurrentUserRequested extends UserEvent {}

class UpdateProfileRequested extends UserEvent {
  final UpdateProfileRequest request;
  
  const UpdateProfileRequested(this.request);
  
  @override
  List<Object?> get props => [request];
}

class LoadGendersRequested extends UserEvent {}

