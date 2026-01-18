import '../../data/models/pub_models.dart';

abstract class PubState {}

class PubInitial extends PubState {}

class PubLoading extends PubState {}

class PubsLoaded extends PubState {
  final List<PubItem> pubs;
  final MyVoteResponse? myVote;

  PubsLoaded({
    required this.pubs,
    this.myVote,
  });
}

class PubAdded extends PubState {
  final PubItem pub;

  PubAdded({required this.pub});
}

class PubVoted extends PubState {
  final PubItem pub;

  PubVoted({required this.pub});
}

class PubError extends PubState {
  final String message;

  PubError({required this.message});
}
