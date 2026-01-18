import 'package:dio/dio.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/errors/exceptions.dart';
import '../models/report_models.dart';

abstract class ReportRemoteDataSource {
  Future<List<ReportReason>> getReportReasons();
  Future<void> createReport(CreateReportRequest request);
}

class ReportRemoteDataSourceImpl implements ReportRemoteDataSource {
  final Dio dio;

  ReportRemoteDataSourceImpl({required this.dio});

  @override
  Future<List<ReportReason>> getReportReasons() async {
    try {
      final response = await dio.get(ApiConstants.reportList);

      if (response.statusCode == 200 && response.data != null) {
        final List<dynamic> data = response.data as List<dynamic>;
        return data.map((json) => ReportReason.fromJson(json as Map<String, dynamic>)).toList();
      } else {
        return [];
      }
    } on DioException catch (e) {
      throw ServerException('Chyba při načítání důvodů nahlášení');
    } catch (e) {
      throw ServerException('Neočekávaná chyba: $e');
    }
  }

  @override
  Future<void> createReport(CreateReportRequest request) async {
    try {
      final response = await dio.post(
        ApiConstants.reportCreate,
        data: request.toJson(),
      );

      if (response.statusCode != 201) {
        throw ServerException('Chyba při vytváření reportu');
      }
    } on DioException catch (e) {
      if (e.response?.data is Map<String, dynamic>) {
        final errorMessage = e.response!.data['error'] as String? ?? 'Chyba při vytváření reportu';
        throw ServerException(errorMessage);
      }
      throw ServerException('Chyba při vytváření reportu');
    } catch (e) {
      throw ServerException('Neočekávaná chyba: $e');
    }
  }
}
