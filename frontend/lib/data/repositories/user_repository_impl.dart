import '../../domain/repositories/user_repository.dart';
import '../datasources/user_remote_datasource.dart';
import '../models/user_models.dart';

class UserRepositoryImpl implements UserRepository {
  final UserRemoteDataSource remoteDataSource;
  
  UserRepositoryImpl({
    required this.remoteDataSource,
  });
  
  @override
  Future<UserWithGender> getCurrentUser() async {
    return await remoteDataSource.getCurrentUser();
  }
  
  @override
  Future<UserWithGender> updateProfile(UpdateProfileRequest request) async {
    final response = await remoteDataSource.updateProfile(request);
    return response.user;
  }
  
  @override
  Future<List<Gender>> getGenders() async {
    return await remoteDataSource.getGenders();
  }
}

