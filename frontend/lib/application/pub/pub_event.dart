import '../../data/models/pub_models.dart';

abstract class PubEvent {}

class LoadPubsRequested extends PubEvent {}

class LoadMyVoteRequested extends PubEvent {}

class AddPubRequested extends PubEvent {
  final String name;

  AddPubRequested({required this.name});
}

class VotePubRequested extends PubEvent {
  final int idPub;

  VotePubRequested({required this.idPub});
}

class ChangeVoteRequested extends PubEvent {
  final int idPub;

  ChangeVoteRequested({required this.idPub});
}
