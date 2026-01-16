import '../../domain/repositories/request_repository.dart';
import '../datasources/request_remote_datasource.dart';
import '../models/request_models.dart';

class RequestRepositoryImpl implements RequestRepository {
  final RequestRemoteDataSource remoteDataSource;
  
  RequestRepositoryImpl({
    required this.remoteDataSource,
  });
  
  @override
  Future<Request?> getRequest() async {
    final response = await remoteDataSource.getRequest();
    return response.request;
  }
  
  @override
  Future<Request> createRequest(CreateRequestRequest request) async {
    final response = await remoteDataSource.createRequest(request);
    return response.request;
  }
  
  @override
  Future<List<Location>> getLocations() async {
    return await remoteDataSource.getLocations();
  }
  
  @override
  Future<List<Language>> getLanguages() async {
    return await remoteDataSource.getLanguages();
  }

  @override
  Future<Request> updateRequest(UpdateRequestRequest request) async {
    final response = await remoteDataSource.updateRequest(request);
    return response.request;
  }

  @override
  Future<void> deleteRequest() async {
    await remoteDataSource.deleteRequest();
  }

  @override
  Future<DeadlineResponse> getDeadline() async {
    return await remoteDataSource.getDeadline();
  }
}

