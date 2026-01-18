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
  
  // Request endpoints
  static const String requestGet = '/api/request/get';
  static const String requestCreate = '/api/request/create';
  static const String requestUpdate = '/api/request/update';
  static const String requestDelete = '/api/request/delete';
  
  // Reference endpoints
  static const String referenceLocations = '/api/reference/locations';
  static const String referenceLanguages = '/api/reference/languages';
  static const String referenceDeadline = '/api/reference/deadline';

  // Group endpoints
  static const String groupCurrent = '/api/group/current';
  static const String groupHistory = '/api/group/history';

  // Pub endpoints
  static const String pubAdd = '/api/pub/add';
  static const String pubGet = '/api/pub/get';
  static const String pubVote = '/api/pub/vote';
  static const String pubMyVote = '/api/pub/my-vote';
  static const String pubChangeVote = '/api/pub/change-vote';

  // Report endpoints
  static const String reportCreate = '/api/report/create';
  static const String reportList = '/api/report/list';
  static const String reportMyReports = '/api/report/my-reports';

  // Group detail endpoint
  static String groupDetail(int id) => '/api/group/$id';
}

