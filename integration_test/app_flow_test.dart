import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:merchant_order_insights/main.dart' as app;
import 'package:path_provider/path_provider.dart';

Future<void> pumpUntil(
  WidgetTester tester,
  Finder finder, {
  Duration timeout = const Duration(seconds: 12),
}) async {
  final end = DateTime.now().add(timeout);
  while (DateTime.now().isBefore(end)) {
    await tester.pump(const Duration(milliseconds: 120));
    if (finder.evaluate().isNotEmpty) return;
  }
  final visible = find.byType(Text).evaluate().map((element) {
    final widget = element.widget;
    return widget is Text ? widget.data : null;
  }).whereType<String>().join(' | ');
  fail('Timed out waiting for $finder. Visible text: $visible');
}

Future<void> pumpFor(WidgetTester tester, Duration duration) async {
  final end = DateTime.now().add(duration);
  while (DateTime.now().isBefore(end)) {
    await tester.pump(const Duration(milliseconds: 120));
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('merchant can log in and review shipping progress', (tester) async {
    app.main();
    final login = find.text('Log in');
    final dashboard = find.text('Orders Statistics');
    final end = DateTime.now().add(const Duration(seconds: 25));
    while (DateTime.now().isBefore(end) &&
        login.evaluate().isEmpty &&
        dashboard.evaluate().isEmpty) {
      await tester.pump(const Duration(milliseconds: 120));
    }

    if (dashboard.evaluate().isNotEmpty) {
      await tester.tap(find.byIcon(Icons.menu));
      await pumpUntil(tester, find.text('Logout'));
      await tester.tap(find.text('Logout'));
      await pumpUntil(tester, login);
    } else {
      await pumpUntil(tester, login, timeout: const Duration(seconds: 5));
    }

    await tester.enterText(find.byType(TextField).at(0), 'merchant@curfox.lk');
    await tester.enterText(find.byType(TextField).at(1), 'Password123');
    await tester.tap(login);
    await pumpUntil(tester, dashboard);

    expect(find.text('Dashboard'), findsOneWidget);
    expect(find.text('Finance Statistics'), findsOneWidget);

    await tester.ensureVisible(find.text('show details'));
    await tester.tap(find.text('show details'));
    await tester.pump(const Duration(milliseconds: 400));
    if (find.text('Pickup Rider Assigned').evaluate().isEmpty) {
      await tester.tap(find.text('show details'));
    }
    await pumpUntil(tester, find.text('Pickup Rider Assigned'));
    expect(find.text('Status Statistics'), findsWidgets);

    await tester.tap(find.byIcon(Icons.arrow_back_ios_new));
    await pumpUntil(tester, find.text('show details'));

    await pumpFor(tester, const Duration(milliseconds: 500));
    await tester.tap(find.byIcon(Icons.menu).hitTestable());
    await tester.pump(const Duration(milliseconds: 400));
    if (find.text('My Orders').evaluate().isEmpty) {
      await tester.tap(find.byIcon(Icons.menu).hitTestable());
    }
    await pumpUntil(tester, find.text('My Orders'));
    await tester.tap(find.text('My Orders').last);
    await pumpUntil(tester, find.text('Confirmed'));
    expect(find.text('My Orders'), findsWidgets);

    await tester.tap(find.text('Confirmed'));
    await pumpUntil(tester, find.textContaining('CFC'));
    expect(find.text('Confirmed'), findsWidgets);

    await tester.tap(find.textContaining('CFC').first);
    await pumpUntil(tester, find.text('View Order Details'));
    await tester.tap(find.byIcon(Icons.close));
    await pumpUntil(tester, find.byIcon(Icons.more_vert));

    await tester.tap(find.byIcon(Icons.more_vert).first);
    await pumpUntil(tester, find.text('History & remarks'));
    await tester.tap(find.text('History & remarks'));
    await pumpUntil(tester, find.text('General Remark'));
    await tester.tap(find.text('General Remark'));
    await pumpUntil(tester, find.textContaining('Stock sold out'));

    await tester.enterText(find.widgetWithText(TextField, 'Add a remark'), 'Call before delivery');
    await tester.tap(find.text('Add remark'));
    await pumpUntil(tester, find.textContaining('Call before delivery'));
    await tester.tap(find.byIcon(Icons.close));
    await pumpFor(tester, const Duration(milliseconds: 600));

    await tester.tap(find.byIcon(Icons.download_outlined));
    await pumpFor(tester, const Duration(seconds: 2));
    final docs = await getTemporaryDirectory();
    final exports = docs
        .listSync()
        .whereType<File>()
        .where((file) => file.path.endsWith('.xlsx'))
        .toList();
    expect(exports, isNotEmpty);

    await tester.tap(find.byIcon(Icons.more_vert).first);
    await pumpUntil(tester, find.text('Track order'));
    await tester.tap(find.text('Track order'));
    await pumpUntil(tester, find.text('Order Tracking'));
    expect(find.textContaining('Status:'), findsOneWidget);
  });
}
