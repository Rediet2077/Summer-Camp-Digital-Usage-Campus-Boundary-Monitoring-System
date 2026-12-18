class AppConstants {
  // App Info
  static const String appName = 'CampGuard';
  static const String appTagline = 'Smart Monitoring for a Safe Camp';
  
  // Data source.
  // true  = use the built-in demo data (works with no backend).
  // false = call the real backend at [baseUrl].
  // Can be changed at build time: flutter run --dart-define=USE_MOCK_DATA=false
  static const bool useMockData = bool.fromEnvironment('USE_MOCK_DATA', defaultValue: true);
  static const Duration requestTimeout = Duration(seconds: 15);

  // Demo accounts (only used when useMockData is true)
  static const String demoStudentEmail = 'student@camp.com';
  static const String demoStudentPassword = 'student123';
  static const String demoSupervisorEmail = 'supervisor@camp.com';
  static const String demoSupervisorPassword = 'supervisor123';

  // Camp boundary defaults (used until the backend sends the real one)
  static const String defaultCampName = 'CampGuard Summer Camp';
  static const double defaultCampLatitude = 9.0300;
  static const double defaultCampLongitude = 38.7400;
  static const double defaultCampRadiusMeters = 500;

  // Usage limits
  static const Duration dailyScreenTimeLimit = Duration(hours: 3);
  static const Duration socialMediaDailyLimit = Duration(minutes: 45);

  // API Endpoints (Update these with your actual backend URLs)
  static const String baseUrl = String.fromEnvironment('API_BASE_URL', defaultValue: 'https://api.campguard.com');
  static const String meEndpoint = '/api/auth/me';
  static const String boundaryEndpoint = '/api/location/boundary';
  static const String notificationsKey = 'notifications_enabled';
  static const String languageKey = 'language';
  static const String biometricKey = 'biometric_auth';
  static const String userJsonKey = 'user_json';
  static const String loginEndpoint = '/api/auth/login';
  static const String registerEndpoint = '/api/auth/register';
  static const String studentEndpoint = '/api/students';
  static const String deviceEndpoint = '/api/devices';
  static const String usageEndpoint = '/api/usage';
  static const String locationEndpoint = '/api/location/events';
  static const String alertsEndpoint = '/api/alerts';
  static const String reportsEndpoint = '/api/reports';
  
  // Storage Keys
  static const String tokenKey = 'auth_token';
  static const String userIdKey = 'user_id';
  static const String userNameKey = 'user_name';
  static const String userRoleKey = 'user_role';
  static const String themeKey = 'theme_mode';
  
  // User Roles
  static const String roleAdmin = 'ADMIN';
  static const String roleManager = 'MANAGER';
  static const String roleSupervisor = 'SUPERVISOR';
  static const String roleStudent = 'STUDENT';
  
  // Usage Categories
  static const String categoryEducation = 'Education';
  static const String categoryProductivity = 'Productivity';
  static const String categorySocialMedia = 'Social Media';
  static const String categoryEntertainment = 'Entertainment';
  static const String categoryGaming = 'Gaming';
  static const String categoryCommunication = 'Communication';
  static const String categoryOther = 'Other';
  static const String categoryUnknown = 'Unknown';
  
  // Alert Types
  static const String alertExcessiveSocialMedia = 'Excessive Social Media';
  static const String alertExcessiveEntertainment = 'Excessive Entertainment';
  static const String alertRestrictedApp = 'Restricted Application';
  static const String alertLeftCamp = 'Student Left Camp';
  static const String alertMonitoringDisabled = 'Monitoring Disabled';
  static const String alertPermissionRemoved = 'Permission Removed';
  static const String alertDeviceOffline = 'Device Offline';
  static const String alertUnusualUsage = 'Unusual Usage Pattern';
  
  // Alert Severity
  static const String severityLow = 'Low';
  static const String severityMedium = 'Medium';
  static const String severityHigh = 'High';
  static const String severityCritical = 'Critical';
  
  // Location Event Types
  static const String eventLeftCamp = 'LEFT_CAMP';
  static const String eventEnteredCamp = 'ENTERED_CAMP';
  static const String eventUnknown = 'UNKNOWN';
  
  // Monitoring Status
  static const String statusActive = 'Active';
  static const String statusInactive = 'Inactive';
  static const String statusPaused = 'Paused';
  static const String statusOffline = 'Offline';
  
  // Camp Boundary Status
  static const String boundaryInside = 'Inside';
  static const String boundaryOutside = 'Outside';
  static const String boundaryUnknown = 'Unknown';
  
  // Date Formats
  static const String dateFormat = 'MMM dd, yyyy';
  static const String timeFormat = 'HH:mm';
  static const String dateTimeFormat = 'MMM dd, yyyy HH:mm';
  
  // Validation
  static const int minPasswordLength = 8;
  static const int maxPasswordLength = 50;
  static const int minNameLength = 2;
  static const int maxNameLength = 100;
  
  // Permissions
  static const String permissionLocation = 'Location';
  static const String permissionUsageAccess = 'Usage Access';
  static const String permissionNotifications = 'Notifications';
  static const String permissionBackgroundLocation = 'Background Location';
}
