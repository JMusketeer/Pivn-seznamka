import '../../core/utils/json_utils.dart';

class Location {
  final int id;
  final String? name;
  
  Location({
    required this.id,
    this.name,
  });
  
  factory Location.fromJson(Map<String, dynamic> json) {
    return Location(
      id: parseJsonInt(json['id']),
      name: json['name']?.toString(),
    );
  }
  
  Map<String, dynamic> toJson() => {
    'id': id,
    if (name != null) 'name': name,
  };
}

class Language {
  final int id;
  final String? name;
  
  Language({
    required this.id,
    this.name,
  });
  
  factory Language.fromJson(Map<String, dynamic> json) {
    return Language(
      id: parseJsonInt(json['id']),
      name: json['name']?.toString(),
    );
  }
  
  Map<String, dynamic> toJson() => {
    'id': id,
    if (name != null) 'name': name,
  };
}

class Request {
  final int id;
  final int? numOfPeople;
  final int? numOfBeers;
  final int? idLocation;
  final bool? sameGender;
  final int? idPreferredLanguage;
  final String? arrivalTime;
  final String? emailUser;
  final DateTime? date;
  final int? idGroup;
  final Location? location;
  
  Request({
    required this.id,
    this.numOfPeople,
    this.numOfBeers,
    this.idLocation,
    this.sameGender,
    this.idPreferredLanguage,
    this.arrivalTime,
    this.emailUser,
    this.date,
    this.idGroup,
    this.location,
  });
  
  factory Request.fromJson(Map<String, dynamic> json) {
    return Request(
      id: parseJsonInt(json['id']),
      numOfPeople: parseJsonIntNullable(json['numOfPeople']),
      numOfBeers: parseJsonIntNullable(json['numOfBeers']),
      idLocation: parseJsonIntNullable(json['idLocation']),
      sameGender: json['sameGender'] as bool?,
      idPreferredLanguage: parseJsonIntNullable(json['idPreferredLanguage']),
      arrivalTime: json['arrivalTime']?.toString(),
      emailUser: json['emailUser']?.toString(),
      date: json['date'] != null ? DateTime.parse(json['date'] as String) : null,
      idGroup: parseJsonIntNullable(json['idGroup']),
      location: json['location'] != null
        ? Location.fromJson(json['location'] as Map<String, dynamic>)
        : null,
    );
  }
  
  Map<String, dynamic> toJson() => {
    'id': id,
    if (numOfPeople != null) 'numOfPeople': numOfPeople,
    if (numOfBeers != null) 'numOfBeers': numOfBeers,
    if (idLocation != null) 'idLocation': idLocation,
    if (sameGender != null) 'sameGender': sameGender,
    if (idPreferredLanguage != null) 'idPreferredLanguage': idPreferredLanguage,
    if (arrivalTime != null) 'arrivalTime': arrivalTime,
    if (emailUser != null) 'emailUser': emailUser,
    if (date != null) 'date': date!.toIso8601String(),
    if (idGroup != null) 'idGroup': idGroup,
    if (location != null) 'location': location!.toJson(),
  };
}

class CreateRequestRequest {
  final int numOfPeople;
  final int numOfBeers;
  final int idLocation;
  final bool sameGender;
  final int idPreferredLanguage;
  
  CreateRequestRequest({
    required this.numOfPeople,
    required this.numOfBeers,
    required this.idLocation,
    required this.sameGender,
    required this.idPreferredLanguage,
  });
  
  Map<String, dynamic> toJson() => {
    'numOfPeople': numOfPeople,
    'numOfBeers': numOfBeers,
    'idLocation': idLocation,
    'sameGender': sameGender,
    'idPreferredLanguage': idPreferredLanguage,
  };
}

class CreateRequestResponse {
  final String message;
  final Request request;
  
  CreateRequestResponse({
    required this.message,
    required this.request,
  });
  
  factory CreateRequestResponse.fromJson(Map<String, dynamic> json) {
    return CreateRequestResponse(
      message: json['message']?.toString() ?? '',
      request: Request.fromJson(json['request'] as Map<String, dynamic>),
    );
  }
}

class GetRequestResponse {
  final Request? request;
  
  GetRequestResponse({
    this.request,
  });
  
  factory GetRequestResponse.fromJson(Map<String, dynamic> json) {
    return GetRequestResponse(
      request: json['request'] != null
        ? Request.fromJson(json['request'] as Map<String, dynamic>)
        : null,
    );
  }
}

class UpdateRequestRequest {
  final int? numOfPeople;
  final int? numOfBeers;
  final int? idLocation;
  final bool? sameGender;
  final int? idPreferredLanguage;
  
  UpdateRequestRequest({
    this.numOfPeople,
    this.numOfBeers,
    this.idLocation,
    this.sameGender,
    this.idPreferredLanguage,
  });
  
  Map<String, dynamic> toJson() => {
    if (numOfPeople != null) 'numOfPeople': numOfPeople,
    if (numOfBeers != null) 'numOfBeers': numOfBeers,
    if (idLocation != null) 'idLocation': idLocation,
    if (sameGender != null) 'sameGender': sameGender,
    if (idPreferredLanguage != null) 'idPreferredLanguage': idPreferredLanguage,
  };
}

class UpdateRequestResponse {
  final String message;
  final Request request;
  
  UpdateRequestResponse({
    required this.message,
    required this.request,
  });
  
  factory UpdateRequestResponse.fromJson(Map<String, dynamic> json) {
    return UpdateRequestResponse(
      message: json['message']?.toString() ?? '',
      request: Request.fromJson(json['request'] as Map<String, dynamic>),
    );
  }
}

class DeleteRequestResponse {
  final String message;
  
  DeleteRequestResponse({
    required this.message,
  });
  
  factory DeleteRequestResponse.fromJson(Map<String, dynamic> json) {
    return DeleteRequestResponse(
      message: json['message']?.toString() ?? '',
    );
  }
}

class DeadlineResponse {
  final int hour;
  final int minute;
  final String time;
  
  DeadlineResponse({
    required this.hour,
    required this.minute,
    required this.time,
  });
  
  factory DeadlineResponse.fromJson(Map<String, dynamic> json) {
    return DeadlineResponse(
      hour: json['hour'] as int,
      minute: json['minute'] as int,
      time: json['time']?.toString() ?? '',
    );
  }
}

