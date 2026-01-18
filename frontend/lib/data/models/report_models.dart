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
