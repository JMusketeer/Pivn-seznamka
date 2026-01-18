import '../../domain/repositories/pub_repository.dart';
import '../datasources/pub_remote_datasource.dart';
import '../models/pub_models.dart';

class PubRepositoryImpl implements PubRepository {
  final PubRemoteDataSource remoteDataSource;

  PubRepositoryImpl({required this.remoteDataSource});

  @override
  Future<GetPubsResponse> getPubs() async {
    return await remoteDataSource.getPubs();
  }

  @override
  Future<AddPubResponse> addPub(AddPubRequest request) async {
    return await remoteDataSource.addPub(request);
  }

  @override
  Future<VotePubResponse> votePub(VotePubRequest request) async {
    return await remoteDataSource.votePub(request);
  }

  @override
  Future<MyVoteResponse> getMyVote() async {
    return await remoteDataSource.getMyVote();
  }

  @override
  Future<VotePubResponse> changeVote(VotePubRequest request) async {
    return await remoteDataSource.changeVote(request);
  }
}
