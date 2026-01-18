import '../../data/models/pub_models.dart';

abstract class PubRepository {
  Future<GetPubsResponse> getPubs();
  Future<AddPubResponse> addPub(AddPubRequest request);
  Future<VotePubResponse> votePub(VotePubRequest request);
  Future<MyVoteResponse> getMyVote();
  Future<VotePubResponse> changeVote(VotePubRequest request);
}
