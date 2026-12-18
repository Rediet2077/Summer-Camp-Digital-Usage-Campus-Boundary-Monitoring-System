/// Time spent in one application during a period.
class AppUsage {
  final String appName;
  final String packageName;
  final String category;
  final Duration duration;
  final int launches;

  /// Change compared with the previous period, as a fraction (0.2 = +20%).
  final double trend;

  const AppUsage({
    required this.appName,
    this.packageName = '',
    required this.category,
    required this.duration,
    this.launches = 0,
    this.trend = 0,
  });

  factory AppUsage.fromJson(Map<String, dynamic> json) => AppUsage(
        appName: json['appName'] as String? ?? '',
        packageName: json['packageName'] as String? ?? '',
        category: json['category'] as String? ?? 'Unknown',
        duration: Duration(minutes: (json['minutes'] as num?)?.toInt() ?? 0),
        launches: (json['launches'] as num?)?.toInt() ?? 0,
        trend: (json['trend'] as num?)?.toDouble() ?? 0,
      );

  Map<String, dynamic> toJson() => {
        'appName': appName,
        'packageName': packageName,
        'category': category,
        'minutes': duration.inMinutes,
        'launches': launches,
        'trend': trend,
      };
}

/// Usage summary for one period (day, week or month).
class UsageSummary {
  final String period; // Daily, Weekly, Monthly
  final Duration total;
  final Duration previousTotal;
  final Duration dailyLimit;
  final List<AppUsage> apps;

  /// One bar per day for the chart, in hours. Last item is today.
  final List<double> dailyHours;
  final List<String> dailyLabels;

  const UsageSummary({
    required this.period,
    required this.total,
    required this.previousTotal,
    required this.dailyLimit,
    required this.apps,
    required this.dailyHours,
    required this.dailyLabels,
  });

  /// Minutes per category, largest first.
  Map<String, Duration> get byCategory {
    final map = <String, Duration>{};
    for (final a in apps) {
      map[a.category] = (map[a.category] ?? Duration.zero) + a.duration;
    }
    final entries = map.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    return Map.fromEntries(entries);
  }

  /// Share of each category in the total, 0..1.
  Map<String, double> get categoryShare {
    final appsTotal = apps.fold<int>(0, (s, a) => s + a.duration.inMinutes);
    if (appsTotal == 0) return {};
    return byCategory.map((k, v) => MapEntry(k, v.inMinutes / appsTotal));
  }

  List<AppUsage> get topApps {
    final sorted = [...apps]..sort((a, b) => b.duration.compareTo(a.duration));
    return sorted;
  }

  /// Change versus the previous period, as a fraction (-0.25 = 25% less).
  double get changeFromPrevious {
    if (previousTotal.inMinutes == 0) return 0;
    return (total.inMinutes - previousTotal.inMinutes) / previousTotal.inMinutes;
  }

  /// How much of the limit is used, 0..1 (can go above 1).
  double get limitProgress {
    if (dailyLimit.inMinutes == 0) return 0;
    final perDay = period == 'Daily' ? total : Duration(minutes: total.inMinutes ~/ dailyHours.length.clamp(1, 31));
    return perDay.inMinutes / dailyLimit.inMinutes;
  }

  bool get isOverLimit => limitProgress > 1;

  factory UsageSummary.fromJson(Map<String, dynamic> json) => UsageSummary(
        period: json['period'] as String? ?? 'Daily',
        total: Duration(minutes: (json['totalMinutes'] as num?)?.toInt() ?? 0),
        previousTotal: Duration(minutes: (json['previousTotalMinutes'] as num?)?.toInt() ?? 0),
        dailyLimit: Duration(minutes: (json['dailyLimitMinutes'] as num?)?.toInt() ?? 0),
        apps: (json['apps'] as List? ?? [])
            .map((e) => AppUsage.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
        dailyHours: (json['dailyHours'] as List? ?? []).map((e) => (e as num).toDouble()).toList(),
        dailyLabels: (json['dailyLabels'] as List? ?? []).map((e) => e.toString()).toList(),
      );
}
