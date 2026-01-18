import '../../data/models/report_models.dart';

abstract class ReportState {}

class ReportInitial extends ReportState {}

class ReportReasonsLoading extends ReportState {}

class ReportReasonsLoaded extends ReportState {
  final List<ReportReason> reasons;

  ReportReasonsLoaded(this.reasons);
}

class ReportReasonsError extends ReportState {
  final String message;

  ReportReasonsError(this.message);
}

class ReportSubmitting extends ReportState {}

class ReportSubmitted extends ReportState {}

class ReportSubmitError extends ReportState {
  final String message;

  ReportSubmitError(this.message);
}
