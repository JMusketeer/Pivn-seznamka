import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/request_repository.dart';
import 'request_event.dart';
import 'request_state.dart';

class RequestBloc extends Bloc<RequestEvent, RequestState> {
  final RequestRepository requestRepository;
  
  RequestBloc({required this.requestRepository}) : super(RequestInitial()) {
    on<LoadRequestRequested>(_onLoadRequestRequested);
    on<CreateRequestRequested>(_onCreateRequestRequested);
    on<UpdateRequestRequested>(_onUpdateRequestRequested);
    on<DeleteRequestRequested>(_onDeleteRequestRequested);
    on<LoadDeadlineRequested>(_onLoadDeadlineRequested);
    on<LoadLocationsRequested>(_onLoadLocationsRequested);
    on<LoadLanguagesRequested>(_onLoadLanguagesRequested);
  }
  
  Future<void> _onLoadRequestRequested(
    LoadRequestRequested event,
    Emitter<RequestState> emit,
  ) async {
    emit(RequestLoading());
    try {
      final request = await requestRepository.getRequest();
      emit(RequestLoaded(request));
    } catch (e) {
      emit(RequestError(_extractErrorMessage(e)));
    }
  }
  
  Future<void> _onCreateRequestRequested(
    CreateRequestRequested event,
    Emitter<RequestState> emit,
  ) async {
    emit(RequestLoading());
    try {
      final request = await requestRepository.createRequest(event.request);
      emit(RequestCreated(request));
    } catch (e) {
      emit(RequestError(_extractErrorMessage(e)));
    }
  }
  
  Future<void> _onLoadLocationsRequested(
    LoadLocationsRequested event,
    Emitter<RequestState> emit,
  ) async {
    try {
      final locations = await requestRepository.getLocations();
      emit(LocationsLoaded(locations));
    } catch (e) {
      emit(RequestError(_extractErrorMessage(e)));
    }
  }
  
  Future<void> _onLoadLanguagesRequested(
    LoadLanguagesRequested event,
    Emitter<RequestState> emit,
  ) async {
    try {
      final languages = await requestRepository.getLanguages();
      emit(LanguagesLoaded(languages));
    } catch (e) {
      emit(RequestError(_extractErrorMessage(e)));
    }
  }
  
  Future<void> _onUpdateRequestRequested(
    UpdateRequestRequested event,
    Emitter<RequestState> emit,
  ) async {
    emit(RequestLoading());
    try {
      final request = await requestRepository.updateRequest(event.request);
      emit(RequestUpdated(request));
    } catch (e) {
      emit(RequestError(_extractErrorMessage(e)));
    }
  }

  Future<void> _onDeleteRequestRequested(
    DeleteRequestRequested event,
    Emitter<RequestState> emit,
  ) async {
    emit(RequestLoading());
    try {
      await requestRepository.deleteRequest();
      emit(RequestDeleted());
    } catch (e) {
      emit(RequestError(_extractErrorMessage(e)));
    }
  }

  Future<void> _onLoadDeadlineRequested(
    LoadDeadlineRequested event,
    Emitter<RequestState> emit,
  ) async {
    try {
      final deadline = await requestRepository.getDeadline();
      emit(DeadlineLoaded(deadline));
    } catch (e) {
      emit(RequestError(_extractErrorMessage(e)));
    }
  }

  String _extractErrorMessage(dynamic error) {
    final errorString = error.toString();
    return errorString
        .replaceFirst('ServerException: ', '')
        .replaceFirst('NetworkException: ', '');
  }
}

