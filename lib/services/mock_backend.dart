import 'dart:math' as math;

import '../constants/app_constants.dart';
import '../models/alert.dart';
import '../models/app_usage.dart';
import '../models/camp_boundary.dart';
import '../models/device.dart';
import '../models/location_event.dart';
import '../models/report.dart';
import '../models/student.dart';
import '../models/user.dart';
import 'api_client.dart';

/// In-memory stand-in for the CampGuard backend.
///
/// Used when [AppConstants.useMockData] is true, so the whole app can be run
/// and demonstrated without a server. Data is created relative to "now" so it
/// always looks current.
class MockBackend {
  MockBackend({DateTime Function()? clock, this.latency = const Duration(milliseconds: 300)})
      : _clock = clock ?? DateTime.now {
    _seed();
  }

  final DateTime Function() _clock;
  final Duration latency;
  int _nextId = 1000;

  DateTime get now => _clock();

  static const studentUser = User(
    id: 'u-7023',
    fullName: 'Abebe Kebede',
    email: AppConstants.demoStudentEmail,
    role: AppConstants.roleStudent,
    studentCode: '7023',
    group: 'Circle 4',
  );

  static const supervisorUser = User(
    id: 'u-sup-1',
    fullName: 'Hanna Tesfaye',
    email: AppConstants.demoSupervisorEmail,
    role: AppConstants.roleSupervisor,
  );

  final Map<String, ({User user, String password})> _accounts = {
    AppConstants.demoStudentEmail: (user: studentUser, password: AppConstants.demoStudentPassword),
    AppConstants.demoSupervisorEmail:
        (user: supervisorUser, password: AppConstants.demoSupervisorPassword),
  };

  final Map<String, User> _sessions = {};
  final List<Student> students = [];
  final List<Device> devices = [];
  final List<Alert> alerts = [];
  final List<LocationEvent> events = [];

  final boundary = const CampBoundary(
    name: AppConstants.defaultCampName,
    centerLatitude: AppConstants.defaultCampLatitude,
    centerLongitude: AppConstants.defaultCampLongitude,
    radiusMeters: AppConstants.defaultCampRadiusMeters,
  );

  Future<void> delay() => latency == Duration.zero ? Future.value() : Future.delayed(latency);

  String newId(String prefix) => '$prefix-${_nextId++}';

  // ---------------------------------------------------------------- auth

  ({String token, User user}) login(String email, String password) {
    final account = _accounts[email.trim().toLowerCase()];
    if (account == null || account.password != password) {
      throw const ApiException('Wrong email or password.', statusCode: 401);
    }
    final token = 'demo-token-${account.user.id}-${now.millisecondsSinceEpoch}';
    _sessions[token] = account.user;
    return (token: token, user: account.user);
  }

  /// Demo "Continue with Google" signs in as the demo student.
  ({String token, User user}) loginWithGoogle() =>
      login(AppConstants.demoStudentEmail, AppConstants.demoStudentPassword);

  User userForToken(String token) {
    final user = _sessions[token];
    if (user != null) return user;
    // Tokens survive an app restart in demo mode: they carry the user id.
    for (final a in _accounts.values) {
      if (token.startsWith('demo-token-${a.user.id}-')) {
        _sessions[token] = a.user;
        return a.user;
      }
    }
    throw const ApiException('Session expired. Please log in again.', statusCode: 401);
  }

  void logout(String token) => _sessions.remove(token);

  // ---------------------------------------------------------------- usage

  static const _dailyApps = <AppUsage>[
    AppUsage(appName: 'YouTube', packageName: 'com.google.android.youtube', category: AppConstants.categoryEducation, duration: Duration(minutes: 65), launches: 9, trend: 0.20),
    AppUsage(appName: 'Chrome', packageName: 'com.android.chrome', category: AppConstants.categoryProductivity, duration: Duration(minutes: 52), launches: 14, trend: -0.05),
    AppUsage(appName: 'TikTok', packageName: 'com.zhiliaoapp.musically', category: AppConstants.categorySocialMedia, duration: Duration(minutes: 20), launches: 6, trend: -0.30),
    AppUsage(appName: 'Instagram', packageName: 'com.instagram.android', category: AppConstants.categorySocialMedia, duration: Duration(minutes: 12), launches: 5, trend: -0.10),
    AppUsage(appName: 'Telegram', packageName: 'org.telegram.messenger', category: AppConstants.categoryCommunication, duration: Duration(minutes: 6), launches: 11, trend: 0.0),
  ];

  UsageSummary usage(String period) {
    final days = switch (period) {
      'Weekly' => 7,
      'Monthly' => 30,
      _ => 7, // Daily view still shows the last 7 days in the chart
    };
    final rnd = math.Random(period.hashCode);
    final factor = switch (period) {
      'Weekly' => 6.4,
      'Monthly' => 27.0,
      _ => 1.0,
    };
    final apps = _dailyApps
        .map((a) => AppUsage(
              appName: a.appName,
              packageName: a.packageName,
              category: a.category,
              duration: Duration(minutes: (a.duration.inMinutes * factor).round()),
              launches: (a.launches * factor).round(),
              trend: a.trend,
            ))
        .toList();
    final todayMinutes = _dailyApps.fold<int>(0, (s, a) => s + a.duration.inMinutes);
    final hours = List<double>.generate(days, (i) {
      if (i == days - 1) return todayMinutes / 60;
      return double.parse((1.6 + rnd.nextDouble() * 2.0).toStringAsFixed(1));
    });
    final labels = List<String>.generate(days, (i) {
      final d = now.subtract(Duration(days: days - 1 - i));
      if (days <= 7) return const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][d.weekday - 1];
      return '${d.day}';
    });
    final total = Duration(minutes: apps.fold<int>(0, (s, a) => s + a.duration.inMinutes));
    final previous = Duration(minutes: (total.inMinutes * (period == 'Daily' ? 1.25 : 1.1)).round());
    return UsageSummary(
      period: period,
      total: total,
      previousTotal: previous,
      dailyLimit: AppConstants.dailyScreenTimeLimit,
      apps: apps,
      dailyHours: hours,
      dailyLabels: labels,
    );
  }

  /// Minutes per hour of the day (24 values) for one app, for the app details chart.
  List<int> hourlyUsage(String appName) {
    final rnd = math.Random(appName.hashCode);
    return List<int>.generate(24, (h) => (h < 6 || h > 22) ? 0 : rnd.nextInt(12));
  }

  // ---------------------------------------------------------------- students & devices

  Student addStudent(Student s) {
    if (students.any((e) => e.id.toLowerCase() == s.id.toLowerCase())) {
      throw ApiException('A student with ID ${s.id} already exists.', statusCode: 409);
    }
    students.insert(0, s);
    return s;
  }

  Device registerDevice({required String name, required String platform, required String code}) {
    final normalized = code.trim().toUpperCase();
    if (!RegExp(r'^[A-Z0-9]{6,12}$').hasMatch(normalized)) {
      throw const ApiException('Invalid enrollment code. Ask your camp supervisor for a new one.', statusCode: 400);
    }
    final device = Device(
      id: newId('dev'),
      name: name.trim(),
      platform: platform,
      studentId: studentUser.id,
      registeredAt: now,
      lastSeen: now,
    );
    devices.add(device);
    return device;
  }

  // ---------------------------------------------------------------- reports

  UsageReport report(String type, DateTime day) {
    final weekly = type == 'Weekly';
    final start = DateTime(day.year, day.month, day.day).subtract(Duration(days: weekly ? day.weekday - 1 : 0));
    final end = start.add(Duration(days: weekly ? 7 : 1));
    final rnd = math.Random(start.millisecondsSinceEpoch ~/ 86400000 + (weekly ? 7 : 1));
    return UsageReport(
      type: type,
      start: start,
      end: end,
      totalStudents: students.length,
      activeDevices: students.where((s) => !s.isOffline).length,
      averageUsage: Duration(minutes: 120 + rnd.nextInt(60)),
      alertsRaised: (weekly ? 18 : 3) + rnd.nextInt(weekly ? 10 : 4),
      boundaryExits: (weekly ? 6 : 1) + rnd.nextInt(weekly ? 5 : 3),
      categoryShare: usage(weekly ? 'Weekly' : 'Daily').categoryShare,
    );
  }

  // ---------------------------------------------------------------- seed data

  void _seed() {
    final t = now;
    DateTime ago({int days = 0, int hours = 0, int minutes = 0}) =>
        t.subtract(Duration(days: days, hours: hours, minutes: minutes));

    students.addAll([
      Student(id: 'ST7023', fullName: 'Abebe Kebede', email: 'student@camp.com', group: 'Circle 4', boundaryStatus: AppConstants.boundaryInside, deviceName: 'Samsung Galaxy A54', todayUsage: const Duration(minutes: 155)),
      const Student(id: 'ST001', fullName: 'John Doe', group: 'Group A', boundaryStatus: AppConstants.boundaryInside, deviceName: 'Samsung Galaxy A54', todayUsage: Duration(minutes: 132)),
      const Student(id: 'ST014', fullName: 'Jane Smith', group: 'Group A', boundaryStatus: AppConstants.boundaryInside, deviceName: 'iPhone 13', todayUsage: Duration(minutes: 98)),
      const Student(id: 'ST023', fullName: 'Mike Johnson', group: 'Group B', boundaryStatus: AppConstants.boundaryOutside, deviceName: 'Google Pixel 7', todayUsage: Duration(minutes: 201)),
      const Student(id: 'ST027', fullName: 'Sarah Wilson', group: 'Group A', boundaryStatus: AppConstants.boundaryInside, deviceName: 'OnePlus 11', todayUsage: Duration(minutes: 76)),
      const Student(id: 'ST041', fullName: 'Tom Brown', group: 'Group B', boundaryStatus: AppConstants.boundaryInside, deviceName: 'Samsung Galaxy S23', todayUsage: Duration(minutes: 143)),
      const Student(id: 'ST006', fullName: 'Emily Davis', group: 'Group A', status: AppConstants.statusOffline, boundaryStatus: AppConstants.boundaryUnknown, deviceName: 'iPhone 14 Pro'),
      const Student(id: 'ST012', fullName: 'Alex Martinez', group: 'Group B', boundaryStatus: AppConstants.boundaryInside, deviceName: 'Xiaomi 13', todayUsage: Duration(minutes: 110)),
    ]);

    devices.add(Device(
      id: 'dev-1',
      name: 'Samsung Galaxy A54',
      platform: 'Android',
      studentId: studentUser.id,
      registeredAt: ago(days: 5),
      lastSeen: ago(minutes: 2),
    ));

    final s = studentUser.id;
    events.addAll([
      LocationEvent(id: 'ev-1', studentId: s, type: AppConstants.eventEnteredCamp, time: ago(hours: 1, minutes: 5), latitude: boundary.centerLatitude, longitude: boundary.centerLongitude, outsideDuration: const Duration(minutes: 38)),
      LocationEvent(id: 'ev-2', studentId: s, type: AppConstants.eventLeftCamp, time: ago(hours: 1, minutes: 43)),
      LocationEvent(id: 'ev-3', studentId: s, type: AppConstants.eventEnteredCamp, time: ago(days: 1, hours: 2)),
      LocationEvent(id: 'ev-4', studentId: s, type: AppConstants.eventLeftCamp, time: ago(days: 1, hours: 3), ),
    ]);

    alerts.addAll([
      Alert(id: 'al-1', category: 'Location', type: 'Entered Camp', severity: AppConstants.severityLow, title: 'You are inside camp', message: 'You entered the camp after 38 minutes outside.', time: ago(hours: 1, minutes: 5), studentId: s),
      Alert(id: 'al-2', category: 'Usage', type: AppConstants.alertExcessiveSocialMedia, severity: AppConstants.severityMedium, title: 'Social media time is high', message: 'You used social media apps for 32 minutes today.', time: ago(minutes: 35), studentId: s),
      Alert(id: 'al-3', category: 'System', type: AppConstants.alertUnusualUsage, severity: AppConstants.severityLow, title: 'Low education recommendation', message: 'Consider spending more time on educational content.', time: ago(hours: 1), studentId: s),
      Alert(id: 'al-4', category: 'System', type: AppConstants.alertDeviceOffline, severity: AppConstants.severityHigh, title: 'Device battery low', message: 'Your device battery is below 20%. Monitoring stops if it turns off.', time: ago(hours: 2), studentId: s, isRead: true),
      Alert(id: 'al-5', category: 'System', type: 'Report', severity: AppConstants.severityLow, title: 'Weekly report ready', message: 'Your weekly usage report is now available.', time: ago(days: 1), studentId: s, isRead: true),
      Alert(id: 'al-6', category: 'Location', type: AppConstants.alertLeftCamp, severity: AppConstants.severityCritical, title: 'Mike Johnson left camp', message: 'Student ST023 (Group B) is outside the camp boundary.', time: ago(minutes: 12), studentId: 'ST023'),
    ]);
  }

  /// Alerts visible to [user]: students see their own, staff see all.
  List<Alert> alertsFor(User user) => user.isStaff
      ? List.of(alerts)
      : alerts.where((a) => a.studentId == user.id).toList();
}
