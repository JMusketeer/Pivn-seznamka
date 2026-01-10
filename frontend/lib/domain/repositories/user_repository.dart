import '../../data/models/user_models.dart';

abstract class UserRepository {
  Future<UserWithGender> getCurrentUser();
  Future<UserWithGender> updateProfile(UpdateProfileRequest request);
  Future<List<Gender>> getGenders();
}

