import '../constants/app_constants.dart';

/// A record of a student crossing the camp boundary.
class LocationEvent {
  final String id;
  final String studentId;
  final String type; // LEFT_CAMP, ENTERED_CAMP, UNKNOWN
  final DateTime time;
  final double? latitude;
  final double? longitude;

  /// For ENTERED_CAMP: how long the student was outside before coming back.
  final Duration? outsideDuration;

  const LocationEvent({
    required this.id,
    required this.studentId,
    required this.type,
    required this.time,
    this.latitude,
    this.longitude,
    this.outsideDuration,
  });

  bool get isEntered => type == AppConstants.eventEnteredCamp;
  bool get isLeft => type == AppConstants.eventLeftCamp;

  String get label => isEntered
      ? 'Entered Camp'
      : isLeft
          ? 'Left Camp'
          : 'Unknown';

  String get statusLabel => isEntered
      ? AppConstants.boundaryInside
      : isLeft
          ? AppConstants.boundaryOutside
          : AppConstants.boundaryUnknown;

  factory LocationEvent.fromJson(Map<String, dynamic> json) => LocationEvent(
        id: json['id'].toString(),
        studentId: json['studentId']?.toString() ?? '',
        type: json['type'] as String? ?? AppConstants.eventUnknown,
        time: DateTime.parse(json['time'] as String),
        latitude: (json['latitude'] as num?)?.toDouble(),
        longitude: (json['longitude'] as num?)?.toDouble(),
        outsideDuration: json['outsideMinutes'] != null
            ? Duration(minutes: (json['outsideMinutes'] as num).toInt())
            : null,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'studentId': studentId,
        'type': type,
        'time': time.toIso8601String(),
        'latitude': latitude,
        'longitude': longitude,
        'outsideMinutes': outsideDuration?.inMinutes,
      };
}
