import '../constants/app_constants.dart';

/// A notification or alert shown to the user.
class Alert {
  final String id;
  final String category; // Usage, Location, System
  final String type; // one of AppConstants.alert*
  final String severity; // Low, Medium, High, Critical
  final String title;
  final String message;
  final DateTime time;
  final String? studentId;
  final bool isRead;
  final bool isResolved;

  const Alert({
    required this.id,
    required this.category,
    required this.type,
    required this.severity,
    required this.title,
    required this.message,
    required this.time,
    this.studentId,
    this.isRead = false,
    this.isResolved = false,
  });

  Alert copyWith({bool? isRead, bool? isResolved}) => Alert(
        id: id,
        category: category,
        type: type,
        severity: severity,
        title: title,
        message: message,
        time: time,
        studentId: studentId,
        isRead: isRead ?? this.isRead,
        isResolved: isResolved ?? this.isResolved,
      );

  int get severityRank => switch (severity) {
        AppConstants.severityCritical => 3,
        AppConstants.severityHigh => 2,
        AppConstants.severityMedium => 1,
        _ => 0,
      };

  factory Alert.fromJson(Map<String, dynamic> json) => Alert(
        id: json['id'].toString(),
        category: json['category'] as String? ?? 'System',
        type: json['type'] as String? ?? '',
        severity: json['severity'] as String? ?? AppConstants.severityLow,
        title: json['title'] as String? ?? '',
        message: json['message'] as String? ?? '',
        time: DateTime.parse(json['time'] as String),
        studentId: json['studentId']?.toString(),
        isRead: json['isRead'] as bool? ?? false,
        isResolved: json['isResolved'] as bool? ?? false,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'category': category,
        'type': type,
        'severity': severity,
        'title': title,
        'message': message,
        'time': time.toIso8601String(),
        'studentId': studentId,
        'isRead': isRead,
        'isResolved': isResolved,
      };
}
