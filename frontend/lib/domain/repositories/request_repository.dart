import '../../data/models/request_models.dart';

abstract class RequestRepository {
  Future<Request?> getRequest();
  Future<Request> createRequest(CreateRequestRequest request);
  Future<Request> updateRequest(UpdateRequestRequest request);
  Future<void> deleteRequest();
  Future<DeadlineResponse> getDeadline();
  Future<List<Location>> getLocations();
  Future<List<Language>> getLanguages();
}

