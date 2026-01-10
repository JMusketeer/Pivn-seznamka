import 'package:dio/dio.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/errors/exceptions.dart';
import '../models/auth_models.dart';

abstract class AuthRemoteDataSource {
  Future<AuthResponse> register(RegisterRequest request);
  Future<AuthResponse> verify(String email, String code);
  Future<void> logout();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final Dio dio;
  
  AuthRemoteDataSourceImpl({required this.dio});
  
  @override
  Future<AuthResponse> register(RegisterRequest request) async {
    try {
      final response = await dio.post(
        ApiConstants.authRegister,
        data: request.toJson(),
      );
      
      // Debug logování odpovědi ze serveru
      print('Register response: ${response.data}');
      
      try {
        return AuthResponse.fromJson(response.data);
      } catch (e) {
        print('Error parsing AuthResponse: $e');
        print('Response data: ${response.data}');
        rethrow;
      }
    } on DioException catch (e) {
      if (e.response != null) {
        final errorMessage = e.response?.data['error'] as String? ?? 
            'Chyba při registraci';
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
  Future<AuthResponse> verify(String email, String code) async {
    try {
      // Očistit kód - odstranit mezery a zajistit, že je to přesně 6 číslic
      final cleanedCode = code.trim().replaceAll(RegExp(r'[^0-9]'), '');
      
      // Debug logování (odstranit v produkci)
      print('Verifying code - Original: "$code" (length: ${code.length})');
      print('Verifying code - Cleaned: "$cleanedCode" (length: ${cleanedCode.length})');
      
      if (cleanedCode.length != 6) {
        throw ServerException('Kód musí být přesně 6 číslic');
      }
      
      final response = await dio.post(
        ApiConstants.authVerify,
        data: {
          'email': email.toLowerCase(),
          'code': cleanedCode,
        },
      );
      
      // Debug logování odpovědi ze serveru
      print('Server response: ${response.data}');
      print('Response type: ${response.data.runtimeType}');
      
      try {
        return AuthResponse.fromJson(response.data);
      } catch (e) {
        print('Error parsing AuthResponse: $e');
        print('Response data: ${response.data}');
        rethrow;
      }
    } on DioException catch (e) {
      if (e.response != null) {
        final errorMessage = e.response?.data['error'] as String? ?? 
            'Neplatný ověřovací kód';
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
  Future<void> logout() async {
    try {
      await dio.post(ApiConstants.authLogout);
    } on DioException catch (e) {
      if (e.response != null) {
        final errorMessage = e.response?.data['error'] as String? ?? 
            'Chyba při odhlášení';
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

