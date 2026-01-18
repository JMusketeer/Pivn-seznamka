import '../../core/utils/json_utils.dart';

class GroupHistoryItem {
  final int id;
  final String name;
  final DateTime createdAt;
  final int participantCount;

  GroupHistoryItem({
    required this.id,
    required this.name,
    required this.createdAt,
    required this.participantCount,
  });

  factory GroupHistoryItem.fromJson(Map<String, dynamic> json) {
    try {
      // Backend returns: date, location, groupMembersCount, idGroup
      final dateStr = json['date']?.toString();
      final createdAt = dateStr != null && dateStr.isNotEmpty
          ? DateTime.parse(dateStr)
          : DateTime.now();

      return GroupHistoryItem(
        id: parseJsonInt(json['idGroup']),
        name: json['location']?.toString() ?? 'Unknown Location',
        createdAt: createdAt,
        participantCount: parseJsonInt(json['groupMembersCount'] ?? 0),
      );
    } catch (e) {
      print('❌ Error parsing GroupHistoryItem: $e');
      print('JSON data: $json');
      rethrow;
    }
  }
}

class GroupUser {
  final String name;
  final String surname;
  final String? faculty;
  final String? favBeer;
  final String email;
  final int? idGender;

  GroupUser({
    required this.name,
    required this.surname,
    this.faculty,
    this.favBeer,
    required this.email,
    this.idGender,
  });

  factory GroupUser.fromJson(Map<String, dynamic> json) {
    return GroupUser(
      name: json['name']?.toString() ?? '',
      surname: json['surname']?.toString() ?? '',
      faculty: json['faculty']?.toString(),
      favBeer: json['favBeer']?.toString(),
      email: json['email']?.toString() ?? '',
      idGender: parseJsonIntNullable(json['idGender']),
    );
  }
}

class GroupRequest {
  final int id;
  final String emailUser;
  final int? idGroup;
  final GroupUser user;

  GroupRequest({
    required this.id,
    required this.emailUser,
    this.idGroup,
    required this.user,
  });

  factory GroupRequest.fromJson(Map<String, dynamic> json) {
    return GroupRequest(
      id: parseJsonInt(json['id']),
      emailUser: json['emailUser']?.toString() ?? '',
      idGroup: parseJsonIntNullable(json['idGroup']),
      user: GroupUser.fromJson(json['user'] as Map<String, dynamic>),
    );
  }
}

class GroupLocation {
  final int id;
  final String name;

  GroupLocation({
    required this.id,
    required this.name,
  });

  factory GroupLocation.fromJson(Map<String, dynamic> json) {
    return GroupLocation(
      id: parseJsonInt(json['id']),
      name: json['name']?.toString() ?? '',
    );
  }
}

class Pub {
  final int id;
  final String name;
  final String? address;

  Pub({
    required this.id,
    required this.name,
    this.address,
  });

  factory Pub.fromJson(Map<String, dynamic> json) {
    return Pub(
      id: parseJsonInt(json['id']),
      name: json['name']?.toString() ?? '',
      address: json['address']?.toString(),
    );
  }
}

class Group {
  final int id;
  final int idLocation;
  final bool lock;
  final GroupLocation location;
  final List<Pub> pubs;
  final List<GroupRequest> requests;

  Group({
    required this.id,
    required this.idLocation,
    required this.lock,
    required this.location,
    required this.pubs,
    required this.requests,
  });

  factory Group.fromJson(Map<String, dynamic> json) {
    return Group(
      id: parseJsonInt(json['id']),
      idLocation: parseJsonInt(json['idLocation']),
      lock: json['lock'] as bool? ?? false,
      location: GroupLocation.fromJson(json['location'] as Map<String, dynamic>),
      pubs: (json['pubs'] as List<dynamic>?)
        ?.map((pub) => Pub.fromJson(pub as Map<String, dynamic>))
        .toList() ?? [],
      requests: (json['requests'] as List<dynamic>?)
        ?.map((req) => GroupRequest.fromJson(req as Map<String, dynamic>))
        .toList() ?? [],
    );
  }
}

class GetGroupResponse {
  final Group? group;
  final String? message;
  final String? reason;
  final bool? isAfterDeadline;

  GetGroupResponse({
    this.group,
    this.message,
    this.reason,
    this.isAfterDeadline,
  });

  factory GetGroupResponse.fromJson(Map<String, dynamic> json) {
    // If we have group data (id field present), parse it as a group
    if (json.containsKey('id')) {
      return GetGroupResponse(
        group: Group.fromJson(json),
      );
    }
    // Otherwise it's an error response with message and reason
    return GetGroupResponse(
      message: json['message']?.toString(),
      reason: json['reason']?.toString(),
      isAfterDeadline: json['isAfterDeadline'] as bool?,
    );
  }
}
