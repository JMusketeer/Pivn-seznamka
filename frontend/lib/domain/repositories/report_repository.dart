import '../../data/models/report_models.dart';

abstract class ReportRepository {
  Future<List<ReportReason>> getReportReasons();
  Future<void> createReport(CreateReportRequest request);
  Future<List<UserReport>> getMyReports();
}
