import '../../core/utils/json_utils.dart';

class Gender {
  final int id;
  final String? type;
  
  Gender({
    required this.id,
    this.type,
  });
  
  factory Gender.fromJson(Map<String, dynamic> json) {
    return Gender(
      id: parseJsonInt(json['id']),
      type: json['type']?.toString(),
    );
  }
  
  Map<String, dynamic> toJson() => {
    'id': id,
    if (type != null) 'type': type,
  };
}

class UserWithGender {
  final String email;
  final bool? verified;
  final String? name;
  final String? surname;
  final int? faculty;
  final String? field;
  final int? semester;
  final String? favBeer;
  final int? idGender;
  final Gender? gender;
  
  UserWithGender({
    required this.email,
    this.verified,
    this.name,
    this.surname,
    this.faculty,
    this.field,
    this.semester,
    this.favBeer,
    this.idGender,
    this.gender,
  });
  
  factory UserWithGender.fromJson(Map<String, dynamic> json) {
    return UserWithGender(
      email: json['email']?.toString() ?? '',
      verified: json['verified'] as bool?,
      name: json['name']?.toString(),
      surname: json['surname']?.toString(),
      faculty: parseJsonIntNullable(json['faculty']),
      field: json['field']?.toString(),
      semester: parseJsonIntNullable(json['semester']),
      favBeer: json['favBeer']?.toString(),
      idGender: parseJsonIntNullable(json['idGender']),
      gender: json['gender'] != null
        ? Gender.fromJson(json['gender'] as Map<String, dynamic>)
        : null,
    );
  }
  
  Map<String, dynamic> toJson() => {
    'email': email,
    if (verified != null) 'verified': verified,
    if (name != null) 'name': name,
    if (surname != null) 'surname': surname,
    if (faculty != null) 'faculty': faculty,
    if (field != null) 'field': field,
    if (semester != null) 'semester': semester,
    if (favBeer != null) 'favBeer': favBeer,
    if (idGender != null) 'idGender': idGender,
    if (gender != null) 'gender': gender!.toJson(),
  };
}

class UpdateProfileRequest {
  final String? name;
  final String? surname;
  final int? faculty;
  final String? field;
  final int? semester;
  final String? favBeer;
  final int? idGender;
  
  UpdateProfileRequest({
    this.name,
    this.surname,
    this.faculty,
    this.field,
    this.semester,
    this.favBeer,
    this.idGender,
  });
  
  Map<String, dynamic> toJson() => {
    if (name != null) 'name': name,
    if (surname != null) 'surname': surname,
    if (faculty != null) 'faculty': faculty,
    if (field != null) 'field': field,
    if (semester != null) 'semester': semester,
    if (favBeer != null) 'favBeer': favBeer,
    if (idGender != null) 'idGender': idGender,
  };
}

class UpdateProfileResponse {
  final String message;
  final UserWithGender user;
  
  UpdateProfileResponse({
    required this.message,
    required this.user,
  });
  
  factory UpdateProfileResponse.fromJson(Map<String, dynamic> json) {
    return UpdateProfileResponse(
      message: json['message']?.toString() ?? '',
      user: UserWithGender.fromJson(json['user'] as Map<String, dynamic>),
    );
  }
}

