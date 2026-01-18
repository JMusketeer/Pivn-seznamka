import 'package:dio/dio.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/errors/exceptions.dart';
import '../models/group_models.dart';

abstract class GroupRemoteDataSource {
  Future<GetGroupResponse> getCurrentGroup();
  Future<List<GroupHistoryItem>> getGroupHistory();
  Future<Group> getGroupDetail(int groupId);
}

class GroupRemoteDataSourceImpl implements GroupRemoteDataSource {
  final Dio dio;

  GroupRemoteDataSourceImpl({required this.dio});

  @override
  Future<GetGroupResponse> getCurrentGroup() async {
    try {
      print('🔍 Fetching group from: ${ApiConstants.groupCurrent}');
      final response = await dio.get(ApiConstants.groupCurrent);

      print('📦 Response status: ${response.statusCode}');
      print('📦 Response data type: ${response.data.runtimeType}');
      print('📦 Response data: ${response.data}');

      // Handle the response data safely
      if (response.data is String) {
        throw ServerException('Server vrátil neplatný formát dat (String)');
      }

      if (response.data is! Map<String, dynamic>) {
        throw ServerException('Server vrátil neočekávaný formát dat: ${response.data.runtimeType}');
      }

      return GetGroupResponse.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      print('❌ DioException: ${e.type}');
      print('❌ Status code: ${e.response?.statusCode}');
      print('❌ Response data: ${e.response?.data}');
      print('❌ Response data type: ${e.response?.data.runtimeType}');
      if (e.response != null && e.response!.statusCode == 404) {
        // 404 is expected when user has no group
        try {
          if (e.response!.data is String) {
            // If response is a string, return a generic not found response
            return GetGroupResponse(
              message: 'Skupina nebyla nalezena',
              reason: 'NOT_FOUND',
              isAfterDeadline: false,
            );
          }

          if (e.response!.data is Map<String, dynamic>) {
            return GetGroupResponse.fromJson(e.response!.data as Map<String, dynamic>);
          }

          return GetGroupResponse(
            message: 'Skupina nebyla nalezena',
            reason: 'NOT_FOUND',
            isAfterDeadline: false,
          );
        } catch (parseError) {
          return GetGroupResponse(
            message: 'Skupina nebyla nalezena',
            reason: 'NOT_FOUND',
            isAfterDeadline: false,
          );
        }
      } else if (e.response != null) {
        String errorMessage = 'Chyba při načítání skupiny';

        try {
          if (e.response!.data is Map<String, dynamic>) {
            errorMessage = e.response!.data['error'] as String? ?? 
                e.response!.data['message'] as String? ??
                errorMessage;
          } else if (e.response!.data is String) {
            errorMessage = e.response!.data as String;
          }
        } catch (_) {
          // Keep default error message
        }

        throw ServerException(errorMessage);
      } else if (e.type == DioExceptionType.connectionTimeout ||
                 e.type == DioExceptionType.receiveTimeout ||
                 e.type == DioExceptionType.sendTimeout) {
        throw NetworkException('Připojení k serveru vypršelo. Zkuste to znovu.');
      } else {
        throw NetworkException('Problém s připojením k serveru');
      }
    } catch (e) {
      if (e is ServerException || e is NetworkException) {
        rethrow;
      }
      throw ServerException('Neočekávaná chyba při zpracování odpovědi: $e');
    }
  }

  @override
  Future<List<GroupHistoryItem>> getGroupHistory() async {
    try {
      print('🔍 Fetching group history from: ${ApiConstants.groupHistory}');
      final response = await dio.get(ApiConstants.groupHistory);

      print('📦 Response status: ${response.statusCode}');
      print('📦 Response data type: ${response.data.runtimeType}');
      print('📦 Response data: ${response.data}');

      if (response.statusCode == 200 && response.data != null) {
        if (response.data is! List) {
          print('❌ Expected List but got ${response.data.runtimeType}');
          return [];
        }

        final List<dynamic> data = response.data as List<dynamic>;
        print('📊 Processing ${data.length} history items');

        final List<GroupHistoryItem> items = [];
        for (var i = 0; i < data.length; i++) {
          try {
            final item = GroupHistoryItem.fromJson(data[i] as Map<String, dynamic>);
            items.add(item);
          } catch (e) {
            print('❌ Error parsing item $i: $e');
            print('Item data: ${data[i]}');
            // Continue with other items instead of failing completely
          }
        }

        return items;
      } else {
        return [];
      }
    } on DioException catch (e) {
      print('❌ DioException in getGroupHistory: ${e.type}');
      print('❌ Status code: ${e.response?.statusCode}');
      print('❌ Response data: ${e.response?.data}');

      if (e.response?.statusCode == 404) {
        return [];
      }

      throw ServerException('Chyba při načítání historie skupin');
    } catch (e, stackTrace) {
      print('❌ Error in getGroupHistory: $e');
      print('❌ Stack trace: $stackTrace');
      throw ServerException('Neočekávaná chyba při načítání historie: $e');
    }
  }

  @override
  Future<Group> getGroupDetail(int groupId) async {
    try {
      print('🔍 Fetching group detail for ID: $groupId');
      final response = await dio.get('/api/group/$groupId');

      print('📦 Response status: ${response.statusCode}');

      if (response.statusCode == 200 && response.data != null) {
        return Group.fromJson(response.data as Map<String, dynamic>);
      } else {
        throw ServerException('Skupina nenalezena');
      }
    } on DioException catch (e) {
      print('❌ DioException in getGroupDetail: ${e.type}');
      print('❌ Status code: ${e.response?.statusCode}');

      if (e.response?.statusCode == 404) {
        throw ServerException('Skupina nenalezena');
      }

      throw ServerException('Chyba při načítání detailu skupiny');
    } catch (e) {
      print('❌ Error in getGroupDetail: $e');
      throw ServerException('Neočekávaná chyba: $e');
    }
  }
}
