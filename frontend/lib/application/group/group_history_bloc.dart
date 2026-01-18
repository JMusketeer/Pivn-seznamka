import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/group_repository.dart';
import 'group_history_event.dart';
import 'group_history_state.dart';

class GroupHistoryBloc extends Bloc<GroupHistoryEvent, GroupHistoryState> {
  final GroupRepository groupRepository;

  GroupHistoryBloc({required this.groupRepository}) : super(GroupHistoryInitial()) {
    print('🏗️ GroupHistoryBloc created');
    on<LoadGroupHistoryRequested>(_onLoadGroupHistoryRequested);
  }

  Future<void> _onLoadGroupHistoryRequested(
    LoadGroupHistoryRequested event,
    Emitter<GroupHistoryState> emit,
  ) async {
    print('🔄 LoadGroupHistoryRequested event received');
    emit(GroupHistoryLoading());
    print('⏳ Emitted GroupHistoryLoading state');

    try {
      print('📡 Calling groupRepository.getGroupHistory()...');
      final groups = await groupRepository.getGroupHistory();
      print('✅ Received ${groups.length} groups from repository');

      for (var i = 0; i < groups.length; i++) {
        print('  Group $i: id=${groups[i].id}, name=${groups[i].name}, participants=${groups[i].participantCount}, date=${groups[i].createdAt}');
      }

      emit(GroupHistoryLoaded(groups));
      print('✅ Emitted GroupHistoryLoaded with ${groups.length} groups');
    } catch (e, stackTrace) {
      print('❌ Error in GroupHistoryBloc: $e');
      print('❌ Stack trace: $stackTrace');
      emit(GroupHistoryError(e.toString()));
      print('❌ Emitted GroupHistoryError: $e');
    }
  }

  @override
  Future<void> close() {
    print('🔚 GroupHistoryBloc closing');
    return super.close();
  }
}
