import '../../data/models/group_models.dart';

abstract class GroupRepository {
  Future<GetGroupResponse> getCurrentGroup();
  Future<List<GroupHistoryItem>> getGroupHistory();
}
