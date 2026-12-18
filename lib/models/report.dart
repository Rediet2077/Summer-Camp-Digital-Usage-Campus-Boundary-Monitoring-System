/// A daily or weekly usage report.
class UsageReport {
  final String type; // Daily or Weekly
  final DateTime start;
  final DateTime end;
  final int totalStudents;
  final int activeDevices;
  final Duration averageUsage;
  final int alertsRaised;
  final int boundaryExits;
  final Map<String, double> categoryShare;

  const UsageReport({
    required this.type,
    required this.start,
    required this.end,
    required this.totalStudents,
    required this.activeDevices,
    required this.averageUsage,
    required this.alertsRaised,
    required this.boundaryExits,
    required this.categoryShare,
  });

  /// Plain CSV text of the report, for export.
  String toCsv() {
    final b = StringBuffer()
      ..writeln('Report,$type')
      ..writeln('Start,${start.toIso8601String()}')
      ..writeln('End,${end.toIso8601String()}')
      ..writeln('Total students,$totalStudents')
      ..writeln('Active devices,$activeDevices')
      ..writeln('Average usage (minutes),${averageUsage.inMinutes}')
      ..writeln('Alerts raised,$alertsRaised')
      ..writeln('Boundary exits,$boundaryExits')
      ..writeln()
      ..writeln('Category,Share (%)');
    categoryShare.forEach((k, v) => b.writeln('$k,${(v * 100).toStringAsFixed(1)}'));
    return b.toString();
  }

  factory UsageReport.fromJson(Map<String, dynamic> json) => UsageReport(
        type: json['type'] as String? ?? 'Daily',
        start: DateTime.parse(json['start'] as String),
        end: DateTime.parse(json['end'] as String),
        totalStudents: (json['totalStudents'] as num?)?.toInt() ?? 0,
        activeDevices: (json['activeDevices'] as num?)?.toInt() ?? 0,
        averageUsage: Duration(minutes: (json['averageUsageMinutes'] as num?)?.toInt() ?? 0),
        alertsRaised: (json['alertsRaised'] as num?)?.toInt() ?? 0,
        boundaryExits: (json['boundaryExits'] as num?)?.toInt() ?? 0,
        categoryShare: Map<String, dynamic>.from(json['categoryShare'] as Map? ?? {})
            .map((k, v) => MapEntry(k, (v as num).toDouble())),
      );
}
