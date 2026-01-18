import '../../data/models/group_models.dart';

abstract class GroupState {}

class GroupInitial extends GroupState {}

class GroupLoading extends GroupState {}

class GroupLoaded extends GroupState {
  final Group group;

  GroupLoaded({required this.group});
}

class GroupNotFound extends GroupState {
  final String message;
  final String? reason;
  final bool isAfterDeadline;

  GroupNotFound({
    required this.message,
    this.reason,
    required this.isAfterDeadline,
  });
}

class GroupError extends GroupState {
  final String message;

  GroupError({required this.message});
}
