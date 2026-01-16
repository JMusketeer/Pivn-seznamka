import 'package:equatable/equatable.dart';
import '../../data/models/request_models.dart';

abstract class RequestState extends Equatable {
  const RequestState();
  
  @override
  List<Object?> get props => [];
}

class RequestInitial extends RequestState {}

class RequestLoading extends RequestState {}

class RequestLoaded extends RequestState {
  final Request? request;
  
  const RequestLoaded(this.request);
  
  @override
  List<Object?> get props => [request];
}

class RequestCreated extends RequestState {
  final Request request;
  
  const RequestCreated(this.request);
  
  @override
  List<Object?> get props => [request];
}

class LocationsLoaded extends RequestState {
  final List<Location> locations;
  
  const LocationsLoaded(this.locations);
  
  @override
  List<Object?> get props => [locations];
}

class LanguagesLoaded extends RequestState {
  final List<Language> languages;
  
  const LanguagesLoaded(this.languages);
  
  @override
  List<Object?> get props => [languages];
}

class RequestUpdated extends RequestState {
  final Request request;
  
  const RequestUpdated(this.request);
  
  @override
  List<Object?> get props => [request];
}

class RequestDeleted extends RequestState {}

class DeadlineLoaded extends RequestState {
  final DeadlineResponse deadline;
  
  const DeadlineLoaded(this.deadline);
  
  @override
  List<Object?> get props => [deadline];
}

class RequestError extends RequestState {
  final String message;
  
  const RequestError(this.message);
  
  @override
  List<Object?> get props => [message];
}

