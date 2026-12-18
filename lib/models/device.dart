import '../constants/app_constants.dart';

/// A phone, tablet or laptop enrolled for monitoring.
class Device {
  final String id;
  final String name;
  final String platform; // Android, iOS or Windows
  final String studentId;
  final String status;
  final DateTime registeredAt;
  final DateTime? lastSeen;

  const Device({
    required this.id,
    required this.name,
    required this.platform,
    required this.studentId,
    this.status = AppConstants.statusActive,
    required this.registeredAt,
    this.lastSeen,
  });

  factory Device.fromJson(Map<String, dynamic> json) => Device(
        id: json['id'].toString(),
        name: json['name'] as String? ?? '',
        platform: json['platform'] as String? ?? 'Android',
        studentId: json['studentId']?.toString() ?? '',
        status: json['status'] as String? ?? AppConstants.statusActive,
        registeredAt: DateTime.parse(json['registeredAt'] as String),
        lastSeen: json['lastSeen'] != null ? DateTime.parse(json['lastSeen'] as String) : null,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'platform': platform,
        'studentId': studentId,
        'status': status,
        'registeredAt': registeredAt.toIso8601String(),
        'lastSeen': lastSeen?.toIso8601String(),
      };
}
