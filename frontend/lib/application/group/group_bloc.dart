import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/group_repository.dart';
import '../../core/errors/exceptions.dart';
import 'group_event.dart';
import 'group_state.dart';

class GroupBloc extends Bloc<GroupEvent, GroupState> {
  final GroupRepository groupRepository;

  GroupBloc({required this.groupRepository}) : super(GroupInitial()) {
    on<LoadCurrentGroupRequested>(_onLoadCurrentGroupRequested);
  }

  Future<void> _onLoadCurrentGroupRequested(
    LoadCurrentGroupRequested event,
    Emitter<GroupState> emit,
  ) async {
    emit(GroupLoading());

    try {
      final response = await groupRepository.getCurrentGroup();

      if (response.group != null) {
        emit(GroupLoaded(group: response.group!));
      } else {
        emit(GroupNotFound(
          message: response.message ?? 'Skupina nebyla nalezena',
          reason: response.reason,
          isAfterDeadline: response.isAfterDeadline ?? false,
        ));
      }
    } on ServerException catch (e) {
      emit(GroupError(message: e.message));
    } on NetworkException catch (e) {
      emit(GroupError(message: e.message));
    } catch (e) {
      emit(GroupError(message: 'Neočekávaná chyba: $e'));
    }
  }
}
