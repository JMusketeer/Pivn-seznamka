import '../../core/utils/json_utils.dart';

class RegisterRequest {
  final String email;
  
  RegisterRequest({required this.email});
  
  Map<String, dynamic> toJson() => {
    'email': email.toLowerCase(),
  };
}

class VerifyRequest {
  final String email;
  final String code;
  
  VerifyRequest({required this.email, required this.code});
  
  Map<String, dynamic> toJson() => {
    'email': email.toLowerCase(),
    'code': code,
  };
}

class User {
  final String email;
  final bool? verified;
  final String? name;
  final String? surname;
  final int? faculty;
  final String? field;
  final int? semester;
  final String? favBeer;
  final int? idGender;
  
  User({
    required this.email,
    this.verified,
    this.name,
    this.surname,
    this.faculty,
    this.field,
    this.semester,
    this.favBeer,
    this.idGender,
  });
  
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      email: json['email']?.toString() ?? '',
      verified: json['verified'] as bool?,
      name: json['name']?.toString(),
      surname: json['surname']?.toString(),
      faculty: parseJsonIntNullable(json['faculty']),
      field: json['field']?.toString(),
      semester: parseJsonIntNullable(json['semester']),
      favBeer: json['favBeer']?.toString(),
      idGender: parseJsonIntNullable(json['idGender']),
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
  };
}

class AuthResponse {
  final String message;
  final String? token;
  final User? user;
  
  AuthResponse({
    required this.message,
    this.token,
    this.user,
  });
  
  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      message: json['message']?.toString() ?? '',
      token: json['token']?.toString(),
      user: json['user'] != null 
        ? User.fromJson(json['user'] as Map<String, dynamic>)
        : null,
    );
  }
}

