import '../../domain/repositories/group_repository.dart';
import '../datasources/group_remote_datasource.dart';
import '../models/group_models.dart';

class GroupRepositoryImpl implements GroupRepository {
  final GroupRemoteDataSource remoteDataSource;

  GroupRepositoryImpl({
    required this.remoteDataSource,
  });

  @override
  Future<GetGroupResponse> getCurrentGroup() async {
    return await remoteDataSource.getCurrentGroup();
  }

  @override
  Future<List<GroupHistoryItem>> getGroupHistory() async {
    return await remoteDataSource.getGroupHistory();
  }
}
