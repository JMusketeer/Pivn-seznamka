import '../../core/utils/json_utils.dart';

class PubItem {
  final int id;
  final String name;
  final int idGroup;
  final int votes;

  PubItem({
    required this.id,
    required this.name,
    required this.idGroup,
    required this.votes,
  });

  factory PubItem.fromJson(Map<String, dynamic> json) {
    return PubItem(
      id: parseJsonInt(json['id']),
      name: json['name']?.toString() ?? '',
      idGroup: parseJsonInt(json['idGroup']),
      votes: parseJsonInt(json['votes'] ?? 0),
    );
  }
}

class GetPubsResponse {
  final List<PubItem> pubs;
  final int count;
  final List<String> names;
  final List<int> votes;

  GetPubsResponse({
    required this.pubs,
    required this.count,
    required this.names,
    required this.votes,
  });

  factory GetPubsResponse.fromJson(Map<String, dynamic> json) {
    final pubsList = (json['pubs'] as List<dynamic>?)
        ?.map((pub) => PubItem.fromJson(pub as Map<String, dynamic>))
        .toList() ?? [];

    return GetPubsResponse(
      pubs: pubsList,
      count: parseJsonInt(json['count'] ?? 0),
      names: (json['names'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      votes: (json['votes'] as List<dynamic>?)?.map((e) => parseJsonInt(e)).toList() ?? [],
    );
  }
}

class AddPubRequest {
  final String name;

  AddPubRequest({required this.name});

  Map<String, dynamic> toJson() => {'name': name};
}

class AddPubResponse {
  final String message;
  final PubItem pub;

  AddPubResponse({
    required this.message,
    required this.pub,
  });

  factory AddPubResponse.fromJson(Map<String, dynamic> json) {
    return AddPubResponse(
      message: json['message']?.toString() ?? '',
      pub: PubItem.fromJson(json['pub'] as Map<String, dynamic>),
    );
  }
}

class VotePubRequest {
  final int idPub;

  VotePubRequest({required this.idPub});

  Map<String, dynamic> toJson() => {'idPub': idPub};
}

class VotePubResponse {
  final String message;
  final PubItem pub;

  VotePubResponse({
    required this.message,
    required this.pub,
  });

  factory VotePubResponse.fromJson(Map<String, dynamic> json) {
    return VotePubResponse(
      message: json['message']?.toString() ?? '',
      pub: PubItem.fromJson(json['pub'] as Map<String, dynamic>),
    );
  }
}

class MyVoteResponse {
  final bool hasVoted;
  final PubVote? vote;

  MyVoteResponse({
    required this.hasVoted,
    this.vote,
  });

  factory MyVoteResponse.fromJson(Map<String, dynamic> json) {
    return MyVoteResponse(
      hasVoted: json['hasVoted'] as bool? ?? false,
      vote: json['vote'] != null
          ? PubVote.fromJson(json['vote'] as Map<String, dynamic>)
          : null,
    );
  }
}

class PubVote {
  final int id;
  final int idPub;
  final int idGroup;
  final String voterUser;
  final PubItem pub;

  PubVote({
    required this.id,
    required this.idPub,
    required this.idGroup,
    required this.voterUser,
    required this.pub,
  });

  factory PubVote.fromJson(Map<String, dynamic> json) {
    return PubVote(
      id: parseJsonInt(json['id']),
      idPub: parseJsonInt(json['idPub']),
      idGroup: parseJsonInt(json['idGroup']),
      voterUser: json['voterUser']?.toString() ?? '',
      pub: PubItem.fromJson(json['pub'] as Map<String, dynamic>),
    );
  }
}
