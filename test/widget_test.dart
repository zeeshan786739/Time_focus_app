import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focus_time_app/main.dart';
import 'package:focus_time_app/services/notification_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('App has no in-app splash tagline screen', (WidgetTester tester) async {
    final navKey = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      FocusFlowApp(
        navigatorKey: navKey,
        notifications: NotificationService(),
      ),
    );
    await tester.pump();
    expect(find.textContaining('Calm focus'), findsNothing);
  });
}
