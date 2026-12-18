import 'package:camp_guard_student/main.dart';
import 'package:camp_guard_student/services/app_services.dart';
import 'package:camp_guard_student/services/mock_backend.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> pumpApp(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.5;
  addTearDown(tester.view.reset);
  final services = AppServices.create(useMock: true, mockBackend: MockBackend(latency: Duration.zero));
  await tester.pumpWidget(CampGuardApp(services: services));
  await tester.pumpAndSettle();
}

Future<void> login(WidgetTester tester, String email, String password) async {
  await tester.tap(find.text('Get Started'));
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(TextFormField).at(0), email);
  await tester.enterText(find.byType(TextFormField).at(1), password);
  await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
  await tester.pumpAndSettle();
}

Future<void> unmount(WidgetTester tester) async {
  // Disposes providers so the location timer stops.
  await tester.pumpWidget(const SizedBox());
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('student logs in and sees their dashboard', (tester) async {
    await pumpApp(tester);
    expect(find.text('Welcome Student!'), findsOneWidget);

    await login(tester, 'student@camp.com', 'student123');
    expect(find.text('Hello, Abebe! 👋'), findsOneWidget);
    expect(find.text("Today's Usage"), findsOneWidget);
    expect(find.text('You are inside'), findsOneWidget);
    expect(find.text('2h 35m'), findsWidgets);

    // Session is saved.
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('auth_token'), isNotNull);
    await unmount(tester);
  });

  testWidgets('wrong password shows an error', (tester) async {
    await pumpApp(tester);
    await login(tester, 'student@camp.com', 'wrong-pass');
    expect(find.text('Wrong email or password.'), findsOneWidget);
    expect(find.text('Hello, Abebe! 👋'), findsNothing);
    await unmount(tester);
  });

  testWidgets('notifications: mark all read clears the badge', (tester) async {
    await pumpApp(tester);
    await login(tester, 'student@camp.com', 'student123');
    await tester.tap(find.byTooltip('Notifications'));
    await tester.pumpAndSettle();
    expect(find.text('Notifications'), findsWidgets);
    await tester.tap(find.text('Mark all read'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    expect(find.text('All caught up'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('supervisor sees the camp overview and can log out', (tester) async {
    await pumpApp(tester);
    await login(tester, 'supervisor@camp.com', 'supervisor123');
    expect(find.text('Camp Overview'), findsOneWidget);
    expect(find.text('Outside Camp'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Staff Tools'), findsOneWidget);
    await tester.scrollUntilVisible(find.widgetWithText(ElevatedButton, 'Logout'), 200);
    await tester.tap(find.widgetWithText(ElevatedButton, 'Logout'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Logout').last);
    await tester.pumpAndSettle();
    expect(find.text('Welcome Student!'), findsOneWidget);
    await unmount(tester);
  });
}
