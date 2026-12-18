import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import 'alert_provider.dart';
import 'auth_provider.dart';
import 'location_provider.dart';
import 'student_provider.dart';
import 'usage_provider.dart';

/// Loads everything the signed-in user needs.
Future<void> loadSessionData(BuildContext context) async {
  final user = context.read<AuthProvider>().user;
  if (user == null) return;
  final alerts = context.read<AlertProvider>();
  final usage = context.read<UsageProvider>();
  final location = context.read<LocationProvider>();
  final students = context.read<StudentProvider>();
  await Future.wait([
    alerts.load(user),
    if (user.isStudent) usage.load('Daily'),
    if (user.isStudent) students.loadDevices(),
    if (user.isStaff) students.load(),
    location.start(user),
  ]);
}

/// Signs out and clears all user data. The root SessionGate then shows the
/// welcome screen.
Future<void> logoutAndReset(BuildContext context) async {
  final navigator = Navigator.of(context);
  final auth = context.read<AuthProvider>();
  context.read<LocationProvider>().reset();
  context.read<AlertProvider>().reset();
  context.read<UsageProvider>().reset();
  context.read<StudentProvider>().reset();
  navigator.popUntil((route) => route.isFirst);
  await auth.logout();
}
