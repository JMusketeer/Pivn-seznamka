import '../../domain/repositories/report_repository.dart';
import '../datasources/report_remote_datasource.dart';
import '../models/report_models.dart';

class ReportRepositoryImpl implements ReportRepository {
  final ReportRemoteDataSource remoteDataSource;

  ReportRepositoryImpl({required this.remoteDataSource});

  @override
  Future<List<ReportReason>> getReportReasons() async {
    return await remoteDataSource.getReportReasons();
  }

  @override
  Future<void> createReport(CreateReportRequest request) async {
    return await remoteDataSource.createReport(request);
  }

  @override
  Future<List<UserReport>> getMyReports() async {
    return await remoteDataSource.getMyReports();
  }
}
