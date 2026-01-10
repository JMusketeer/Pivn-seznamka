import '../../data/datasources/api_client.dart';
import '../../data/datasources/auth_remote_datasource.dart';
import '../../data/datasources/user_remote_datasource.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../data/repositories/user_repository_impl.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/repositories/user_repository.dart';
import '../../application/auth/auth_bloc.dart';
import '../../application/user/user_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class Injection {
  static final ApiClient _apiClient = ApiClient();
  static final FlutterSecureStorage _storage = const FlutterSecureStorage();
  
  // Data Sources
  static AuthRemoteDataSource get authRemoteDataSource {
    return AuthRemoteDataSourceImpl(dio: _apiClient.dio);
  }
  
  static UserRemoteDataSource get userRemoteDataSource {
    return UserRemoteDataSourceImpl(dio: _apiClient.dio);
  }
  
  // Repositories
  static AuthRepository get authRepository {
    return AuthRepositoryImpl(
      remoteDataSource: authRemoteDataSource,
      storage: _storage,
    );
  }
  
  static UserRepository get userRepository {
    return UserRepositoryImpl(
      remoteDataSource: userRemoteDataSource,
    );
  }
  
  // Blocs
  static AuthBloc get authBloc {
    return AuthBloc(authRepository: authRepository);
  }
  
  static UserBloc get userBloc {
    return UserBloc(userRepository: userRepository);
  }
}

