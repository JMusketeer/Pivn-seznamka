import '../../data/models/group_models.dart';

abstract class GroupHistoryState {}

class GroupHistoryInitial extends GroupHistoryState {}

class GroupHistoryLoading extends GroupHistoryState {}

class GroupHistoryLoaded extends GroupHistoryState {
  final List<GroupHistoryItem> groups;

  GroupHistoryLoaded(this.groups);
}

class GroupHistoryError extends GroupHistoryState {
  final String message;

  GroupHistoryError(this.message);
}
