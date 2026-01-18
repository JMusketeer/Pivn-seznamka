import '../../core/utils/json_utils.dart';

class ReportReason {
  final int id;
  final String name;
  final int weight;

  ReportReason({
    required this.id,
    required this.name,
    required this.weight,
  });

  factory ReportReason.fromJson(Map<String, dynamic> json) {
    return ReportReason(
      id: parseJsonInt(json['id']),
      name: json['name']?.toString() ?? '',
      weight: parseJsonInt(json['weight'] ?? 0),
    );
  }
}

class UserReport {
  final int id;
  final String reportedUser;
  final String reporterUser;
  final int idReportList;
  final int idGroup;

  UserReport({
    required this.id,
    required this.reportedUser,
    required this.reporterUser,
    required this.idReportList,
    required this.idGroup,
  });

  factory UserReport.fromJson(Map<String, dynamic> json) {
    return UserReport(
      id: parseJsonInt(json['id']),
      reportedUser: json['reportedUser']?.toString() ?? '',
      reporterUser: json['reporterUser']?.toString() ?? '',
      idReportList: parseJsonInt(json['idReportList']),
      idGroup: parseJsonInt(json['idGroup']),
    );
  }
}

class CreateReportRequest {
  final String reportedUser;
  final int idReportList;
  final int idGroup;

  CreateReportRequest({
    required this.reportedUser,
    required this.idReportList,
    required this.idGroup,
  });

  Map<String, dynamic> toJson() {
    return {
      'reportedUser': reportedUser,
      'idReportList': idReportList,
      'idGroup': idGroup,
    };
  }
}
