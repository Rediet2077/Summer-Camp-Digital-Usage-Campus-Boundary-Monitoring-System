import '../constants/app_constants.dart';

/// A camper registered by camp staff.
class Student {
  final String id;
  final String fullName;
  final String email;
  final String phone;
  final String group;
  final String status;
  final String boundaryStatus;
  final String? deviceName;
  final DateTime? startDate;
  final DateTime? endDate;
  final Duration todayUsage;

  const Student({
    required this.id,
    required this.fullName,
    this.email = '',
    this.phone = '',
    required this.group,
    this.status = AppConstants.statusActive,
    this.boundaryStatus = AppConstants.boundaryUnknown,
    this.deviceName,
    this.startDate,
    this.endDate,
    this.todayUsage = Duration.zero,
  });

  bool get isInside => boundaryStatus == AppConstants.boundaryInside;
  bool get isOutside => boundaryStatus == AppConstants.boundaryOutside;
  bool get isActive => status == AppConstants.statusActive;
  bool get isOffline => status == AppConstants.statusOffline;

  Student copyWith({
    String? status,
    String? boundaryStatus,
    String? deviceName,
    Duration? todayUsage,
  }) =>
      Student(
        id: id,
        fullName: fullName,
        email: email,
        phone: phone,
        group: group,
        status: status ?? this.status,
        boundaryStatus: boundaryStatus ?? this.boundaryStatus,
        deviceName: deviceName ?? this.deviceName,
        startDate: startDate,
        endDate: endDate,
        todayUsage: todayUsage ?? this.todayUsage,
      );

  factory Student.fromJson(Map<String, dynamic> json) => Student(
        id: json['id'].toString(),
        fullName: json['fullName'] as String? ?? '',
        email: json['email'] as String? ?? '',
        phone: json['phone'] as String? ?? '',
        group: json['group'] as String? ?? '',
        status: json['status'] as String? ?? AppConstants.statusActive,
        boundaryStatus: json['boundaryStatus'] as String? ?? AppConstants.boundaryUnknown,
        deviceName: json['deviceName'] as String?,
        startDate: json['startDate'] != null ? DateTime.parse(json['startDate'] as String) : null,
        endDate: json['endDate'] != null ? DateTime.parse(json['endDate'] as String) : null,
        todayUsage: Duration(minutes: (json['todayUsageMinutes'] as num?)?.toInt() ?? 0),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'fullName': fullName,
        'email': email,
        'phone': phone,
        'group': group,
        'status': status,
        'boundaryStatus': boundaryStatus,
        'deviceName': deviceName,
        'startDate': startDate?.toIso8601String(),
        'endDate': endDate?.toIso8601String(),
        'todayUsageMinutes': todayUsage.inMinutes,
      };
}
