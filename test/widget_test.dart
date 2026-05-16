import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focus_time_app/main.dart';
import 'package:focus_time_app/services/notification_service.dart';

void main() {
  testWidgets('App builds and shows splash branding', (WidgetTester tester) async {
    final navKey = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      FocusTimeApp(
        navigatorKey: navKey,
        notifications: NotificationService(),
      ),
    );
    await tester.pump();
    expect(find.text('Focus Time'), findsOneWidget);
    expect(find.textContaining('Calm focus'), findsOneWidget);
  });
}
