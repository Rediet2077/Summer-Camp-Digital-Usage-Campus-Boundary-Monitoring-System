import '../constants/app_constants.dart';
import 'alert_api.dart';
import 'api_client.dart';
import 'auth_api.dart';
import 'location_api.dart';
import 'location_service.dart';
import 'mock_backend.dart';
import 'report_api.dart';
import 'student_api.dart';
import 'usage_api.dart';

/// Creates and holds every service the app uses.
class AppServices {
  final ApiClient client;
  final MockBackend? mock;
  final AuthApi auth;
  final StudentApi students;
  final UsageApi usage;
  final LocationApi location;
  final AlertApi alerts;
  final ReportApi reports;
  final LocationSource locationSource;

  AppServices._({
    required this.client,
    required this.mock,
    required this.auth,
    required this.students,
    required this.usage,
    required this.location,
    required this.alerts,
    required this.reports,
    required this.locationSource,
  });

  bool get isDemo => mock != null;

  /// [useMock] defaults to [AppConstants.useMockData].
  factory AppServices.create({bool? useMock, MockBackend? mockBackend, ApiClient? client}) {
    final api = client ?? ApiClient();
    final mock = (useMock ?? AppConstants.useMockData) ? (mockBackend ?? MockBackend()) : null;
    return AppServices._(
      client: api,
      mock: mock,
      auth: AuthApi(api, mock: mock),
      students: StudentApi(api, mock: mock),
      usage: UsageApi(api, mock: mock),
      location: LocationApi(api, mock: mock),
      alerts: AlertApi(api, mock: mock),
      reports: ReportApi(api, mock: mock),
      locationSource:
          mock != null ? SimulatedLocationSource(() => mock.boundary) : GpsLocationSource(),
    );
  }
}
