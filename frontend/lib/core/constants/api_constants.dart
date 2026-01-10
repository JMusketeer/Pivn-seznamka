import '../config/app_config.dart';

class ApiConstants {
  static const String baseUrl = AppConfig.baseUrl;
  
  // Auth endpoints
  static const String authRegister = '/api/auth/register';
  static const String authVerify = '/api/auth/verify';
  static const String authLogout = '/api/auth/logout';
  
  // User endpoints
  static const String userMe = '/api/user/me';
  static const String userProfile = '/api/user/profile';
  static const String userGenders = '/api/user/genders';
}

