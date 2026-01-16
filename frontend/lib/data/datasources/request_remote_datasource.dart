import 'package:dio/dio.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/errors/exceptions.dart';
import '../models/request_models.dart';

abstract class RequestRemoteDataSource {
  Future<GetRequestResponse> getRequest();
  Future<CreateRequestResponse> createRequest(CreateRequestRequest request);
  Future<UpdateRequestResponse> updateRequest(UpdateRequestRequest request);
  Future<DeleteRequestResponse> deleteRequest();
  Future<DeadlineResponse> getDeadline();
  Future<List<Location>> getLocations();
  Future<List<Language>> getLanguages();
}

class RequestRemoteDataSourceImpl implements RequestRemoteDataSource {
  final Dio dio;
  
  RequestRemoteDataSourceImpl({required this.dio});
  
  @override
  Future<GetRequestResponse> getRequest() async {
    try {
      final response = await dio.get(ApiConstants.requestGet);
      return GetRequestResponse.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      if (e.response != null) {
        final errorMessage = e.response?.data['error'] as String? ?? 
            'Chyba při načítání requestu';
        throw ServerException(errorMessage);
      } else if (e.type == DioExceptionType.connectionTimeout ||
                 e.type == DioExceptionType.receiveTimeout ||
                 e.type == DioExceptionType.sendTimeout) {
        throw NetworkException('Připojení k serveru vypršelo. Zkuste to znovu.');
      } else {
        throw NetworkException('Problém s připojením k serveru');
      }
    }
  }
  
  @override
  Future<CreateRequestResponse> createRequest(CreateRequestRequest request) async {
    try {
      final response = await dio.post(
        ApiConstants.requestCreate,
        data: request.toJson(),
      );
      return CreateRequestResponse.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      if (e.response != null) {
        final errorMessage = e.response?.data['error'] as String? ?? 
            'Chyba při vytváření requestu';
        throw ServerException(errorMessage);
      } else if (e.type == DioExceptionType.connectionTimeout ||
                 e.type == DioExceptionType.receiveTimeout ||
                 e.type == DioExceptionType.sendTimeout) {
        throw NetworkException('Připojení k serveru vypršelo. Zkuste to znovu.');
      } else {
        throw NetworkException('Problém s připojením k serveru');
      }
    }
  }
  
  @override
  Future<List<Location>> getLocations() async {
    try {
      final response = await dio.get(ApiConstants.referenceLocations);
      // Safely handle response.data - it should be a List, but handle edge cases
      dynamic data = response.data;
      if (data is! List) {
        throw ServerException('Očekávaný seznam lokací, ale obdržen jiný formát dat');
      }
      final List<dynamic> dataList = data as List<dynamic>;
      return dataList.map((json) => Location.fromJson(json as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      if (e.response != null) {
        final errorMessage = e.response?.data['error'] as String? ?? 
            'Chyba při načítání lokací';
        throw ServerException(errorMessage);
      } else if (e.type == DioExceptionType.connectionTimeout ||
                 e.type == DioExceptionType.receiveTimeout ||
                 e.type == DioExceptionType.sendTimeout) {
        throw NetworkException('Připojení k serveru vypršelo. Zkuste to znovu.');
      } else {
        throw NetworkException('Problém s připojením k serveru');
      }
    }
  }
  
  @override
  Future<List<Language>> getLanguages() async {
    try {
      final response = await dio.get(ApiConstants.referenceLanguages);
      // Safely handle response.data - it should be a List, but handle edge cases
      dynamic data = response.data;
      if (data is! List) {
        throw ServerException('Očekávaný seznam jazyků, ale obdržen jiný formát dat');
      }
      final List<dynamic> dataList = data as List<dynamic>;
      return dataList.map((json) => Language.fromJson(json as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      if (e.response != null) {
        final errorMessage = e.response?.data['error'] as String? ?? 
            'Chyba při načítání jazyků';
        throw ServerException(errorMessage);
      } else if (e.type == DioExceptionType.connectionTimeout ||
                 e.type == DioExceptionType.receiveTimeout ||
                 e.type == DioExceptionType.sendTimeout) {
        throw NetworkException('Připojení k serveru vypršelo. Zkuste to znovu.');
      } else {
        throw NetworkException('Problém s připojením k serveru');
      }
    }
  }

  @override
  Future<UpdateRequestResponse> updateRequest(UpdateRequestRequest request) async {
    try {
      final response = await dio.put(
        ApiConstants.requestUpdate,
        data: request.toJson(),
      );
      return UpdateRequestResponse.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      if (e.response != null) {
        final errorMessage = e.response?.data['error'] as String? ?? 
            'Chyba při aktualizaci requestu';
        throw ServerException(errorMessage);
      } else if (e.type == DioExceptionType.connectionTimeout ||
                 e.type == DioExceptionType.receiveTimeout ||
                 e.type == DioExceptionType.sendTimeout) {
        throw NetworkException('Připojení k serveru vypršelo. Zkuste to znovu.');
      } else {
        throw NetworkException('Problém s připojením k serveru');
      }
    }
  }

  @override
  Future<DeleteRequestResponse> deleteRequest() async {
    try {
      final response = await dio.delete(ApiConstants.requestDelete);
      return DeleteRequestResponse.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      if (e.response != null) {
        final errorMessage = e.response?.data['error'] as String? ?? 
            'Chyba při mazání requestu';
        throw ServerException(errorMessage);
      } else if (e.type == DioExceptionType.connectionTimeout ||
                 e.type == DioExceptionType.receiveTimeout ||
                 e.type == DioExceptionType.sendTimeout) {
        throw NetworkException('Připojení k serveru vypršelo. Zkuste to znovu.');
      } else {
        throw NetworkException('Problém s připojením k serveru');
      }
    }
  }

  @override
  Future<DeadlineResponse> getDeadline() async {
    try {
      final response = await dio.get(ApiConstants.referenceDeadline);
      return DeadlineResponse.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      if (e.response != null) {
        final errorMessage = e.response?.data['error'] as String? ?? 
            'Chyba při načítání deadline';
        throw ServerException(errorMessage);
      } else if (e.type == DioExceptionType.connectionTimeout ||
                 e.type == DioExceptionType.receiveTimeout ||
                 e.type == DioExceptionType.sendTimeout) {
        throw NetworkException('Připojení k serveru vypršelo. Zkuste to znovu.');
      } else {
        throw NetworkException('Problém s připojením k serveru');
      }
    }
  }
}

