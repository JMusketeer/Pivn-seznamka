import '../../data/models/report_models.dart';

abstract class ReportEvent {}

class LoadReportReasonsRequested extends ReportEvent {}

class SubmitReportRequested extends ReportEvent {
  final CreateReportRequest request;

  SubmitReportRequested(this.request);
}
