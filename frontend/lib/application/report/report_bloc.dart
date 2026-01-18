import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/report_repository.dart';
import 'report_event.dart';
import 'report_state.dart';

class ReportBloc extends Bloc<ReportEvent, ReportState> {
  final ReportRepository reportRepository;

  ReportBloc({required this.reportRepository}) : super(ReportInitial()) {
    on<LoadReportReasonsRequested>(_onLoadReportReasonsRequested);
    on<LoadMyReportsRequested>(_onLoadMyReportsRequested);
    on<SubmitReportsRequested>(_onSubmitReportsRequested);
  }

  Future<void> _onLoadReportReasonsRequested(
    LoadReportReasonsRequested event,
    Emitter<ReportState> emit,
  ) async {
    emit(ReportReasonsLoading());
    try {
      final reasons = await reportRepository.getReportReasons();
      final myReports = await reportRepository.getMyReports();
      emit(ReportDataLoaded(reasons: reasons, myReports: myReports));
    } catch (e) {
      emit(ReportReasonsError(e.toString()));
    }
  }

  Future<void> _onLoadMyReportsRequested(
    LoadMyReportsRequested event,
    Emitter<ReportState> emit,
  ) async {
    try {
      final currentState = state;
      if (currentState is ReportDataLoaded) {
        final myReports = await reportRepository.getMyReports();
        emit(ReportDataLoaded(reasons: currentState.reasons, myReports: myReports));
      }
    } catch (e) {
      // Silently fail or handle error
    }
  }

  Future<void> _onSubmitReportsRequested(
    SubmitReportsRequested event,
    Emitter<ReportState> emit,
  ) async {
    final currentState = state;
    if (currentState is! ReportDataLoaded) return;

    emit(ReportSubmitting(
      reasons: currentState.reasons,
      myReports: currentState.myReports,
    ));

    try {
      // Submit all reports
      for (final request in event.requests) {
        await reportRepository.createReport(request);
      }

      // Reload reports to get updated list
      final myReports = await reportRepository.getMyReports();
      emit(ReportSubmitted());

      // Return to loaded state with updated reports
      emit(ReportDataLoaded(
        reasons: currentState.reasons,
        myReports: myReports,
      ));
    } catch (e) {
      emit(ReportSubmitError(
        message: e.toString(),
        reasons: currentState.reasons,
        myReports: currentState.myReports,
      ));
    }
  }
}
