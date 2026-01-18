import 'package:dio/dio.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/errors/exceptions.dart';
import '../models/pub_models.dart';

abstract class PubRemoteDataSource {
  Future<GetPubsResponse> getPubs();
  Future<AddPubResponse> addPub(AddPubRequest request);
  Future<VotePubResponse> votePub(VotePubRequest request);
  Future<MyVoteResponse> getMyVote();
  Future<VotePubResponse> changeVote(VotePubRequest request);
}

class PubRemoteDataSourceImpl implements PubRemoteDataSource {
  final Dio dio;

  PubRemoteDataSourceImpl({required this.dio});

  @override
  Future<GetPubsResponse> getPubs() async {
    try {
      final response = await dio.get(ApiConstants.pubGet);
      return GetPubsResponse.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      if (e.response != null) {
        final errorMessage = e.response?.data['error'] as String? ?? 
            'Chyba při načítání hospod';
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
  Future<AddPubResponse> addPub(AddPubRequest request) async {
    try {
      final response = await dio.post(
        ApiConstants.pubAdd,
        data: request.toJson(),
      );
      return AddPubResponse.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      if (e.response != null) {
        final errorMessage = e.response?.data['error'] as String? ?? 
            'Chyba při přidávání hospody';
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
  Future<VotePubResponse> votePub(VotePubRequest request) async {
    try {
      final response = await dio.post(
        ApiConstants.pubVote,
        data: request.toJson(),
      );
      return VotePubResponse.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      if (e.response != null) {
        final errorMessage = e.response?.data['error'] as String? ?? 
            'Chyba při hlasování';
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
  Future<MyVoteResponse> getMyVote() async {
    try {
      final response = await dio.get(ApiConstants.pubMyVote);
      return MyVoteResponse.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      if (e.response != null) {
        final errorMessage = e.response?.data['error'] as String? ?? 
            'Chyba při načítání hlasu';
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
  Future<VotePubResponse> changeVote(VotePubRequest request) async {
    try {
      final response = await dio.put(
        ApiConstants.pubChangeVote,
        data: request.toJson(),
      );
      return VotePubResponse.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      if (e.response != null) {
        final errorMessage = e.response?.data['error'] as String? ?? 
            'Chyba při změně hlasu';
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
