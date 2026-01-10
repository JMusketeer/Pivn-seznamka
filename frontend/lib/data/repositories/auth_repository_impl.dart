import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';
import '../models/auth_models.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final FlutterSecureStorage storage;
  
  static const String _tokenKey = 'auth_token';
  static const String _userKey = 'user_data';
  
  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.storage,
  });
  
  @override
  Future<void> register(RegisterRequest request) async {
    await remoteDataSource.register(request);
  }
  
  @override
  Future<User> verify(String email, String code) async {
    final response = await remoteDataSource.verify(email, code);
    
    // Uložit token pokud existuje
    if (response.token != null) {
      await storage.write(key: _tokenKey, value: response.token!);
    }
    
    // Uložit user data pokud existuje
    if (response.user != null) {
      await storage.write(
        key: _userKey,
        value: jsonEncode(response.user!.toJson()),
      );
      return response.user!;
    }
    
    throw Exception('Uživatelská data nebyla vrácena ze serveru');
  }
  
  @override
  Future<void> logout() async {
    try {
      await remoteDataSource.logout();
    } catch (e) {
      // I když logout na serveru selže, smažeme lokální data
      print('Logout error: $e');
    } finally {
      await storage.delete(key: _tokenKey);
      await storage.delete(key: _userKey);
    }
  }
  
  @override
  Future<String?> getToken() async {
    return await storage.read(key: _tokenKey);
  }
  
  @override
  Future<User?> getUser() async {
    final userJson = await storage.read(key: _userKey);
    if (userJson == null) return null;
    return User.fromJson(jsonDecode(userJson) as Map<String, dynamic>);
  }
}

