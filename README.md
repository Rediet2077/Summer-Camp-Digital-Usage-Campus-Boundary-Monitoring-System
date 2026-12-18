# CampGuard - Flutter Mobile App

CampGuard is a comprehensive digital monitoring and camp management system designed for summer camps and intensive training programs. This Flutter mobile application provides the user interface for students, managers, and supervisors to monitor device usage and track camp boundary status.

## Features

### 🎯 Core Functionality
- **Student Management**: Register and manage student profiles
- **Device Registration**: Enroll and monitor student devices (Android/iOS/Windows)
- **Usage Analytics**: Track and analyze application usage with detailed statistics
- **Camp Boundary Monitoring**: Geofencing with real-time location tracking
- **Alerts System**: Multi-severity alert management and notifications
- **Reports**: Daily and weekly usage reports with export options
- **Student Profiles**: Detailed student information with activity timelines

### 📱 Screens Included
1. **Welcome Screen** - App introduction with smooth animations
2. **Login Screen** - Secure authentication with Google login option
3. **Dashboard** - Overview with stats, usage charts, and recent activities
4. **Add Student** - Comprehensive form for student registration
5. **Device Registration** - Enroll devices with platform selection
6. **Usage Analytics** - Time-based usage charts and category breakdowns
7. **Camp Boundary** - Interactive map with geofence visualization
8. **Location Events** - Track student movements in/out of camp
9. **Alerts** - Severity-based alert management
10. **Reports** - Daily/weekly reports with export functionality
11. **Students List** - Searchable and filterable student directory
12. **Student Profile** - Detailed view with tabs for overview, activity, and timeline
13. **Settings** - App preferences and account management

## Technology Stack

### Frontend
- **Flutter** 3.44.8
- **Dart** 3.12.2

### Key Dependencies
- `http` ^1.1.0 - API communication
- `provider` ^6.1.1 - State management
- `shared_preferences` ^2.2.2 - Local storage
- `geolocator` ^10.1.0 - Location services
- `google_maps_flutter` ^2.5.0 - Map integration
- `fl_chart` ^0.65.0 - Charts and graphs
- `font_awesome_flutter` ^10.6.0 - Icons
- `intl` ^0.19.0 - Internationalization
- `flutter_svg` ^2.0.9 - SVG support

## Project Structure

```
lib/
├── constants/
│   ├── app_theme.dart          # Theme configuration (dark/light)
│   └── app_constants.dart      # App-wide constants
├── models/                     # User, Student, Device, AppUsage, LocationEvent,
│                               # CampBoundary, Alert, UsageReport
├── screens/                    # All app screens
│   ├── welcome_screen.dart
│   ├── login_screen.dart
│   ├── dashboard_screen.dart
│   ├── add_student_screen.dart
│   ├── device_registration_screen.dart
│   ├── usage_analytics_screen.dart
│   ├── camp_boundary_screen.dart
│   ├── location_events_screen.dart
│   ├── alerts_screen.dart
│   ├── reports_screen.dart
│   ├── students_list_screen.dart
│   ├── student_profile_screen.dart
│   └── settings_screen.dart
├── providers/                  # Provider state: auth, usage, alerts, location
│                               # (geofence), students, settings
├── services/                   # API client, one API class per area,
│                               # demo backend, location (GPS) service
├── utils/                      # Formatters, validators, geo (haversine) math
├── widgets/
│   └── stat_card.dart         # Reusable stat card widget
└── main.dart                   # App entry point
```

## Setup Instructions

### Prerequisites
- Flutter SDK 3.44.8 or higher
- Dart SDK 3.12.2 or higher
- Android Studio / VS Code with Flutter extensions
- Git

### Installation

1. **Clone the repository**
```bash
git clone https://github.com/Rediet2077/Summer-Camp-Digital-Usage-Campus-Boundary-Monitoring-System.git
cd Summer-Camp-Digital-Usage-Campus-Boundary-Monitoring-System
```

2. **Install dependencies**
```bash
flutter pub get
```

3. **Run the app**
```bash
# On connected device or emulator
flutter run

# For specific platform
flutter run -d <device_id>
```

4. **Build for production**
```bash
# Android
flutter build apk --release

# iOS
flutter build ios --release
```

## Configuration

### API Endpoints
Update the base URL and endpoints in `lib/constants/app_constants.dart`:
```dart
static const String baseUrl = 'https://api.campguard.com';
```

### Theme Customization
Modify colors and styles in `lib/constants/app_theme.dart`:
```dart
static const Color primaryColor = Color(0xFF1E3A8A);
static const Color secondaryColor = Color(0xFF3B82F6);
```

### Google Maps Setup

1. **Android**: Add your API key in `android/app/src/main/AndroidManifest.xml`:
```xml
<meta-data
    android:name="com.google.android.geo.API_KEY"
    android:value="YOUR_API_KEY_HERE"/>
```

2. **iOS**: Add your API key in `ios/Runner/AppDelegate.swift`:
```swift
GMSServices.provideAPIKey("YOUR_API_KEY_HERE")
```

## Features by Screen

### Dashboard
- Real-time student and device statistics
- Usage by category pie chart
- Most used applications list
- Recent app activity
- Bottom navigation bar

### Usage Analytics
- Time period selector (Day/Week/Month)
- Usage trend line chart
- Category breakdown with percentages
- Top applications with trends
- Progress indicators

### Camp Boundary
- Drawn map of the camp circle with your real position at true scale
  (works on every platform with no Maps API key; `google_maps_flutter` is installed
  if you want to switch to Google Maps)
- Circular geofence visualization
- Student location markers
- Inside/Outside status indicators
- Legend and boundary settings

### Alerts
- Severity-based filtering (Critical/High/Medium/Low)
- Dismissible alert cards
- Alert details modal
- Resolve functionality
- Mark all as read option

### Reports
- Daily and weekly reports
- Date/week selector
- Bar and line charts
- Export options (PDF/CSV/Email)
- Summary statistics

## Demo Mode (no backend needed)

By default the app runs on a built-in demo backend (`lib/services/mock_backend.dart`),
so every screen works right away. Demo accounts (also shown on the login screen):

| Role | Email | Password |
|------|-------|----------|
| Student | `student@camp.com` | `student123` |
| Supervisor | `supervisor@camp.com` | `supervisor123` |

- **Student** sees their own usage, camp status, location history and notifications.
- **Supervisor** sees the camp overview, the student list (search, filter, sort, add),
  reports (CSV export to clipboard) and all alerts.
- On the Camp Status screen, **"Demo: simulate leaving camp"** moves the student outside the
  boundary so you can see the geofence, the location event and the alert being created.

To use a real backend, turn demo mode off and give the server address:

```bash
flutter run --dart-define=USE_MOCK_DATA=false --dart-define=API_BASE_URL=https://your-server.com
```

With demo mode off, the location comes from the device GPS (`geolocator`).

## State Management

The app uses **Provider**. All providers are created in `main.dart` (`MultiProvider`):

| Provider | What it holds |
|----------|---------------|
| `AuthProvider` | Signed-in user, login/logout, saved session (`shared_preferences`) |
| `UsageProvider` | Daily / weekly / monthly usage summaries |
| `AlertProvider` | Notifications, filters, read / resolved state |
| `LocationProvider` | Camp boundary, inside/outside status, boundary events, alerts on crossing |
| `StudentProvider` | Student directory (staff) and the user's devices |
| `SettingsProvider` | Notifications, language and biometric preferences |

Example:
```dart
context.read<AuthProvider>().login(email, password);
final unread = context.watch<AlertProvider>().unreadCount;
```

## API Integration

`lib/services/` contains one class per area. Each one calls the REST endpoints in
`app_constants.dart`, or the demo backend when demo mode is on:
- `auth_api.dart` - Authentication (`POST /api/auth/login`, `GET /api/auth/me`)
- `student_api.dart` - Students and device enrollment
- `usage_api.dart` - Usage summaries
- `location_api.dart` - Camp boundary and location events
- `alert_api.dart` - Alerts (list, create, mark read, resolve, delete)
- `report_api.dart` - Daily and weekly reports

## Testing

```bash
# Run all tests
flutter test

# Run with coverage
flutter test --coverage

# Run specific test file
flutter test test/widget_test.dart
```

- `test/unit_test.dart` - formatters, validators, geofence math, models, and providers
  (login, alerts, students, leaving/entering camp)
- `test/widget_test.dart` - login, wrong password, notifications, supervisor view and logout

### Run in a browser
```bash
flutter run -d chrome
```

## Deployment

### Android
1. Update `android/app/build.gradle` with version and signing config
2. Generate release APK: `flutter build apk --release`
3. Generate AAB for Play Store: `flutter build appbundle`

### iOS
1. Update version in `ios/Runner/Info.plist`
2. Configure signing in Xcode
3. Build: `flutter build ios --release`
4. Archive and upload via Xcode

## Design Guidelines

### Colors
- **Primary**: Dark Blue (#1E3A8A)
- **Secondary**: Blue (#3B82F6)
- **Success**: Green (#10B981)
- **Warning**: Orange (#F59E0B)
- **Error**: Red (#EF4444)

### Typography
- **Headers**: Bold, 20-32px
- **Body**: Regular, 14-16px
- **Captions**: 11-13px

### Spacing
- Small: 8px
- Medium: 16px
- Large: 24px
- XLarge: 32px

## Contributing

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## License

This project is part of the Summer Camp Digital Usage & Campus Boundary Monitoring System.

## Support

For issues, questions, or suggestions:
- Create an issue on GitHub
- Contact: [Repository Owner]

## Acknowledgments

- Flutter team for the amazing framework
- Contributors and testers
- Design inspiration from modern camp management systems

---

**Version**: 1.0.0  
**Last Updated**: September 30, 2026  
**Platform**: Flutter (Android/iOS/Web)
