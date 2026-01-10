import '../../data/models/auth_models.dart';

abstract class AuthRepository {
  Future<void> register(RegisterRequest request);
  Future<User> verify(String email, String code);
  Future<void> logout();
  Future<String?> getToken();
  Future<User?> getUser();
}

