import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/report_repository.dart';
import 'report_event.dart';
import 'report_state.dart';

class ReportBloc extends Bloc<ReportEvent, ReportState> {
  final ReportRepository reportRepository;

  ReportBloc({required this.reportRepository}) : super(ReportInitial()) {
    on<LoadReportReasonsRequested>(_onLoadReportReasonsRequested);
    on<SubmitReportRequested>(_onSubmitReportRequested);
  }

  Future<void> _onLoadReportReasonsRequested(
    LoadReportReasonsRequested event,
    Emitter<ReportState> emit,
  ) async {
    emit(ReportReasonsLoading());
    try {
      final reasons = await reportRepository.getReportReasons();
      emit(ReportReasonsLoaded(reasons));
    } catch (e) {
      emit(ReportReasonsError(e.toString()));
    }
  }

  Future<void> _onSubmitReportRequested(
    SubmitReportRequested event,
    Emitter<ReportState> emit,
  ) async {
    emit(ReportSubmitting());
    try {
      await reportRepository.createReport(event.request);
      emit(ReportSubmitted());
    } catch (e) {
      emit(ReportSubmitError(e.toString()));
    }
  }
}
