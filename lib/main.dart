import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'constants/app_theme.dart';
import 'providers/alert_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/location_provider.dart';
import 'providers/settings_provider.dart';
import 'providers/student_provider.dart';
import 'providers/usage_provider.dart';
import 'screens/dashboard_screen.dart';
import 'screens/welcome_screen.dart';
import 'services/app_services.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(CampGuardApp(services: AppServices.create()));
}

class CampGuardApp extends StatelessWidget {
  final AppServices services;

  const CampGuardApp({super.key, required this.services});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<AppServices>.value(value: services),
        ChangeNotifierProvider(
          create: (_) => AuthProvider(services.auth, services.client)..restoreSession(),
        ),
        ChangeNotifierProvider(create: (_) => SettingsProvider()..load()),
        ChangeNotifierProvider(create: (_) => UsageProvider(services.usage)),
        ChangeNotifierProvider(create: (_) => AlertProvider(services.alerts)),
        ChangeNotifierProvider(create: (_) => StudentProvider(services.students)),
        ChangeNotifierProvider(
          create: (context) => LocationProvider(
            services.location,
            services.locationSource,
            onAlert: (alert) => context.read<AlertProvider>().add(alert),
          ),
        ),
      ],
      child: MaterialApp(
        title: 'CampGuard',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.light, // Screens are designed for the light theme
        home: const SessionGate(),
      ),
    );
  }
}

/// Root route. Shows the dashboard when signed in, otherwise the welcome screen.
/// Login and logout only change [AuthProvider]; this widget switches the page.
class SessionGate extends StatelessWidget {
  const SessionGate({super.key});

  @override
  Widget build(BuildContext context) {
    final status = context.select<AuthProvider, AuthStatus>((a) => a.status);
    return switch (status) {
      AuthStatus.unknown => const Scaffold(
          backgroundColor: AppTheme.lightBackground,
          body: Center(child: CircularProgressIndicator(color: AppTheme.primaryColor)),
        ),
      AuthStatus.loggedIn => const DashboardScreen(),
      AuthStatus.loggedOut => const WelcomeScreen(),
    };
  }
}
