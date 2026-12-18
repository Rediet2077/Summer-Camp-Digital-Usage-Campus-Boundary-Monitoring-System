import '../constants/app_constants.dart';

/// The signed-in user (a student, supervisor, manager or admin).
class User {
  final String id;
  final String fullName;
  final String email;
  final String role;
  final String? studentCode;
  final String? group;
  final String status;

  const User({
    required this.id,
    required this.fullName,
    required this.email,
    required this.role,
    this.studentCode,
    this.group,
    this.status = AppConstants.statusActive,
  });

  String get firstName => fullName.trim().split(RegExp(r'\s+')).first;

  String get initials {
    final parts = fullName.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  bool get isStudent => role == AppConstants.roleStudent;

  /// Supervisors, managers and admins can open the staff tools.
  bool get isStaff => !isStudent;

  /// Short line shown under the name, e.g. "@7023 • Circle 4".
  String get subtitle {
    final parts = <String>[
      if (studentCode != null && studentCode!.isNotEmpty) '@$studentCode',
      if (group != null && group!.isNotEmpty) group!,
      if (isStaff) _roleLabel,
    ];
    return parts.join(' • ');
  }

  String get _roleLabel => role[0] + role.substring(1).toLowerCase();

  factory User.fromJson(Map<String, dynamic> json) => User(
        id: json['id'].toString(),
        fullName: json['fullName'] as String? ?? json['name'] as String? ?? '',
        email: json['email'] as String? ?? '',
        role: (json['role'] as String? ?? AppConstants.roleStudent).toUpperCase(),
        studentCode: json['studentCode'] as String?,
        group: json['group'] as String?,
        status: json['status'] as String? ?? AppConstants.statusActive,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'fullName': fullName,
        'email': email,
        'role': role,
        'studentCode': studentCode,
        'group': group,
        'status': status,
      };
}
