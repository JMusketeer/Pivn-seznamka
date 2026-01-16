import 'package:dio/dio.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/errors/exceptions.dart';
import '../models/user_models.dart';

abstract class UserRemoteDataSource {
  Future<UserWithGender> getCurrentUser();
  Future<UpdateProfileResponse> updateProfile(UpdateProfileRequest request);
  Future<List<Gender>> getGenders();
}

class UserRemoteDataSourceImpl implements UserRemoteDataSource {
  final Dio dio;
  
  UserRemoteDataSourceImpl({required this.dio});
  
  @override
  Future<UserWithGender> getCurrentUser() async {
    try {
      final response = await dio.get(ApiConstants.userMe);
      return UserWithGender.fromJson(response.data);
    } on DioException catch (e) {
      if (e.response != null) {
        final errorMessage = e.response?.data['error'] as String? ?? 
            'Chyba při načítání uživatele';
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
  Future<UpdateProfileResponse> updateProfile(UpdateProfileRequest request) async {
    try {
      final response = await dio.put(
        ApiConstants.userProfile,
        data: request.toJson(),
      );
      return UpdateProfileResponse.fromJson(response.data);
    } on DioException catch (e) {
      if (e.response != null) {
        final errorMessage = e.response?.data['error'] as String? ?? 
            'Chyba při aktualizaci profilu';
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
  Future<List<Gender>> getGenders() async {
    try {
      final response = await dio.get(ApiConstants.userGenders);
      // Safely handle response.data - it should be a List, but handle edge cases
      dynamic data = response.data;
      if (data is! List) {
        throw ServerException('Očekávaný seznam genderů, ale obdržen jiný formát dat');
      }
      final List<dynamic> dataList = data as List<dynamic>;
      return dataList.map((json) => Gender.fromJson(json as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      if (e.response != null) {
        final errorMessage = e.response?.data['error'] as String? ?? 
            'Chyba při načítání genderů';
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

