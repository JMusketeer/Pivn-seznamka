import '../../data/models/report_models.dart';

abstract class ReportEvent {}

class LoadReportReasonsRequested extends ReportEvent {}

class LoadMyReportsRequested extends ReportEvent {}

class SubmitReportsRequested extends ReportEvent {
  final List<CreateReportRequest> requests;

  SubmitReportsRequested(this.requests);
}
