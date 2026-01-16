import 'package:equatable/equatable.dart';
import '../../data/models/request_models.dart';

abstract class RequestEvent extends Equatable {
  const RequestEvent();
  
  @override
  List<Object?> get props => [];
}

class LoadRequestRequested extends RequestEvent {}

class CreateRequestRequested extends RequestEvent {
  final CreateRequestRequest request;
  
  const CreateRequestRequested(this.request);
  
  @override
  List<Object?> get props => [request];
}

class LoadLocationsRequested extends RequestEvent {}

class LoadLanguagesRequested extends RequestEvent {}

class UpdateRequestRequested extends RequestEvent {
  final UpdateRequestRequest request;
  
  const UpdateRequestRequested(this.request);
  
  @override
  List<Object?> get props => [request];
}

class DeleteRequestRequested extends RequestEvent {}

class LoadDeadlineRequested extends RequestEvent {}

