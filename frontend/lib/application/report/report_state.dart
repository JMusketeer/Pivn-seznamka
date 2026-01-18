import '../../data/models/report_models.dart';

abstract class ReportState {}

class ReportInitial extends ReportState {}

class ReportReasonsLoading extends ReportState {}

class ReportDataLoaded extends ReportState {
  final List<ReportReason> reasons;
  final List<UserReport> myReports;

  ReportDataLoaded({
    required this.reasons,
    required this.myReports,
  });
}

class ReportReasonsError extends ReportState {
  final String message;

  ReportReasonsError(this.message);
}

class ReportSubmitting extends ReportState {
  final List<ReportReason> reasons;
  final List<UserReport> myReports;

  ReportSubmitting({
    required this.reasons,
    required this.myReports,
  });
}

class ReportSubmitted extends ReportState {}

class ReportSubmitError extends ReportState {
  final String message;
  final List<ReportReason> reasons;
  final List<UserReport> myReports;

  ReportSubmitError({
    required this.message,
    required this.reasons,
    required this.myReports,
  });
}
