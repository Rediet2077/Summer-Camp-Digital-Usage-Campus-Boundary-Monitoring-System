import 'package:camp_guard_student/constants/app_constants.dart';
import 'package:camp_guard_student/models/alert.dart';
import 'package:camp_guard_student/models/app_usage.dart';
import 'package:camp_guard_student/models/camp_boundary.dart';
import 'package:camp_guard_student/models/student.dart';
import 'package:camp_guard_student/models/user.dart';
import 'package:camp_guard_student/providers/alert_provider.dart';
import 'package:camp_guard_student/providers/location_provider.dart';
import 'package:camp_guard_student/providers/student_provider.dart';
import 'package:camp_guard_student/services/api_client.dart';
import 'package:camp_guard_student/services/app_services.dart';
import 'package:camp_guard_student/services/location_service.dart';
import 'package:camp_guard_student/services/mock_backend.dart';
import 'package:camp_guard_student/utils/formatters.dart';
import 'package:camp_guard_student/utils/geo_utils.dart';
import 'package:camp_guard_student/utils/validators.dart';
import 'package:flutter_test/flutter_test.dart';

AppServices demoServices() =>
    AppServices.create(useMock: true, mockBackend: MockBackend(latency: Duration.zero));

void main() {
  group('Formatters', () {
    test('duration', () {
      expect(Formatters.duration(const Duration(minutes: 155)), '2h 35m');
      expect(Formatters.duration(const Duration(minutes: 52)), '52m');
      expect(Formatters.duration(const Duration(minutes: 65)), '1h 05m');
    });

    test('timeAgo', () {
      final now = DateTime(2026, 7, 1, 12);
      expect(Formatters.timeAgo(now.subtract(const Duration(seconds: 10)), now: now), 'Just now');
      expect(Formatters.timeAgo(now.subtract(const Duration(minutes: 1)), now: now), '1 minute ago');
      expect(Formatters.timeAgo(now.subtract(const Duration(hours: 3)), now: now), '3 hours ago');
    });

    test('percentChange', () {
      expect(Formatters.percentChange(0.2), '+20%');
      expect(Formatters.percentChange(-0.75), '-75%');
    });
  });

  group('Validators', () {
    test('email', () {
      expect(Validators.email('a@b.com'), isNull);
      expect(Validators.email('not-an-email'), isNotNull);
      expect(Validators.email(''), isNotNull);
    });

    test('phone is optional but checked', () {
      expect(Validators.phone(''), isNull);
      expect(Validators.phone('+251 911 234 567'), isNull);
      expect(Validators.phone('abc'), isNotNull);
    });
  });

  group('Geofence', () {
    const camp = CampBoundary(name: 'Camp', centerLatitude: 9.03, centerLongitude: 38.74, radiusMeters: 500);

    test('distance of 0.01 degree latitude is about 1.1 km', () {
      final d = GeoUtils.distanceMeters(9.03, 38.74, 9.04, 38.74);
      expect(d, closeTo(1112, 5));
    });

    test('contains', () {
      expect(camp.contains(9.03, 38.74), isTrue);
      expect(camp.contains(9.033, 38.74), isTrue); // ~330 m
      expect(camp.contains(9.036, 38.74), isFalse); // ~670 m
    });
  });

  group('Models', () {
    test('user initials and staff role', () {
      expect(MockBackend.studentUser.initials, 'AK');
      expect(MockBackend.studentUser.subtitle, '@7023 • Circle 4');
      expect(MockBackend.studentUser.isStaff, isFalse);
      expect(MockBackend.supervisorUser.isStaff, isTrue);
    });

    test('user json round trip', () {
      final u = User.fromJson(MockBackend.studentUser.toJson());
      expect(u.fullName, 'Abebe Kebede');
      expect(u.role, AppConstants.roleStudent);
    });

    test('usage summary category share adds up to 1', () {
      final summary = MockBackend(latency: Duration.zero).usage('Daily');
      final total = summary.categoryShare.values.fold<double>(0, (a, b) => a + b);
      expect(total, closeTo(1, 0.0001));
      expect(summary.topApps.first.appName, 'YouTube');
      expect(Formatters.duration(summary.total), '2h 35m');
    });

    test('usage limit', () {
      const s = UsageSummary(
        period: 'Daily',
        total: Duration(hours: 4),
        previousTotal: Duration(hours: 2),
        dailyLimit: Duration(hours: 3),
        apps: [],
        dailyHours: [4],
        dailyLabels: ['Mon'],
      );
      expect(s.isOverLimit, isTrue);
      expect(s.changeFromPrevious, 1.0);
    });
  });

  group('AuthApi (demo)', () {
    test('valid and invalid login', () async {
      final services = demoServices();
      final result = await services.auth.login('student@camp.com', 'student123');
      expect(result.user.fullName, 'Abebe Kebede');
      expect(await services.auth.me(result.token), isA<User>());
      expect(() => services.auth.login('student@camp.com', 'wrong'), throwsA(isA<ApiException>()));
    });
  });

  group('AlertProvider', () {
    test('filters, unread count and mark all read', () async {
      final services = demoServices();
      final p = AlertProvider(services.alerts);
      await p.load(MockBackend.supervisorUser);
      expect(p.all, isNotEmpty);
      expect(p.unreadCount, greaterThan(0));

      p.setCategory('Location');
      expect(p.visible.every((a) => a.category == 'Location'), isTrue);

      p.setCategory('All');
      p.setSeverity(AppConstants.severityCritical);
      expect(p.visible.every((a) => a.severity == AppConstants.severityCritical), isTrue);

      await p.markAllRead();
      expect(p.unreadCount, 0);
    });

    test('student only sees own alerts', () async {
      final p = AlertProvider(demoServices().alerts);
      await p.load(MockBackend.studentUser);
      expect(p.all.every((a) => a.studentId == MockBackend.studentUser.id), isTrue);
    });
  });

  group('StudentProvider', () {
    test('search, filter, sort and add', () async {
      final p = StudentProvider(demoServices().students);
      await p.load();
      expect(p.total, 8);

      p.search('jane');
      expect(p.visible.single.fullName, 'Jane Smith');
      p.search('');

      p.setFilter('Outside');
      expect(p.visible.single.id, 'ST023');
      p.setFilter('All');

      p.setSort(StudentSort.location);
      expect(p.visible.first.isOutside, isTrue);

      final err = await p.addStudent(const Student(id: 'ST999', fullName: 'New Camper', group: 'Group C'));
      expect(err, isNull);
      expect(p.total, 9);
      expect(p.filterOptions, contains('Group C'));

      final dup = await p.addStudent(const Student(id: 'ST999', fullName: 'Copy', group: 'Group C'));
      expect(dup, contains('already exists'));
    });

    test('device registration checks the code', () async {
      final p = StudentProvider(demoServices().students);
      expect(
        () => p.registerDevice(name: 'Phone', platform: 'Android', enrollmentCode: '!!'),
        throwsA(isA<ApiException>()),
      );
      final d = await p.registerDevice(name: 'Phone', platform: 'Android', enrollmentCode: 'abc123');
      expect(d.name, 'Phone');
      expect(p.devices, contains(d));
    });
  });

  group('LocationProvider', () {
    test('leaving and re-entering camp records events and alerts', () async {
      final services = demoServices();
      final raised = <Alert>[];
      final p = LocationProvider(services.location, services.locationSource, onAlert: (a) async => raised.add(a));

      await p.start(MockBackend.studentUser, interval: const Duration(hours: 1));
      expect(p.isInside, isTrue);
      final before = p.events.length;

      await p.toggleSimulatedOutside();
      expect(p.isOutside, isTrue);
      expect(p.events.first.type, AppConstants.eventLeftCamp);
      expect(raised.last.type, AppConstants.alertLeftCamp);

      await p.toggleSimulatedOutside();
      expect(p.isInside, isTrue);
      expect(p.events.first.type, AppConstants.eventEnteredCamp);
      expect(p.events.first.outsideDuration, isNotNull);
      expect(p.events.length, before + 2);
      expect(raised.length, 2);
      p.dispose();
    });

    test('reports a clear error when location is not available', () async {
      final services = demoServices();
      final p = LocationProvider(services.location, _FailingSource());
      await p.start(MockBackend.studentUser, interval: const Duration(hours: 1));
      expect(p.error, 'GPS off');
      p.dispose();
    });
  });
}

class _FailingSource implements LocationSource {
  @override
  Future<GeoPoint> currentPosition() async => throw const LocationUnavailable('GPS off');
}
