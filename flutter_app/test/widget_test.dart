import 'package:altra_admin/app.dart';
import 'package:altra_admin/data/demo_store.dart';
import 'package:altra_admin/screens/login_screen.dart';
import 'package:altra_admin/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('demo operational changes persist in device-local preferences', () async {
    await DemoStore.saveOrderStatuses({'#AL-2841': 'Ready'});
    await DemoStore.saveDishes([{'name': 'Zanzibar pilau', 'price': 'TZS 18000'}]);
    await DemoStore.saveSetting('order-alerts', false);

    expect(await DemoStore.loadOrderStatuses(), {'#AL-2841': 'Ready'});
    expect(await DemoStore.loadDishes(), [{'name': 'Zanzibar pilau', 'price': 'TZS 18000'}]);
    expect(await DemoStore.loadSetting('order-alerts', fallback: true), isFalse);
  });

  testWidgets('shows the Altra studio splash on launch', (tester) async {
    await tester.pumpWidget(const AltraAdminApp());
    expect(find.text('ALTRA'), findsOneWidget);
    expect(find.text('RESTAURANT STUDIO'), findsOneWidget);
  });

  testWidgets('demo email sign-in opens the dashboard', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(MaterialApp(theme: buildAltraTheme(), home: const LoginScreen()));
    await tester.enterText(find.byType(TextFormField).last, 'Altra2026!');
    await tester.ensureVisible(find.text('Enter the studio'));
    await tester.tap(find.text('Enter the studio'));
    await tester.pumpAndSettle();

    expect(find.text('Good evening, Manager'), findsOneWidget);
    expect(find.text('ALTRA STUDIO'), findsOneWidget);
    expect(find.text('DEMO ENVIRONMENT'), findsOneWidget);
  });
}
