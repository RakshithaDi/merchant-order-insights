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
  fail('Timed out waiting for $finder');
}

Future<void> pumpFor(WidgetTester tester, Duration duration) async {
  final end = DateTime.now().add(duration);
  while (DateTime.now().isBefore(end)) {
    await tester.pump(const Duration(milliseconds: 120));
  }
}

Future<void> capture(
  WidgetTester tester,
  String name, {
  Duration settle = const Duration(milliseconds: 1200),
}) async {
  await pumpFor(tester, settle);
  final docs = await getApplicationDocumentsDirectory();
  final request = File('${docs.path}/screenshot_request');
  final done = File('${docs.path}/screenshot_done');
  if (done.existsSync()) done.deleteSync();
  await request.writeAsString(name, flush: true);
  final end = DateTime.now().add(const Duration(seconds: 12));
  while (DateTime.now().isBefore(end)) {
    await tester.pump(const Duration(milliseconds: 120));
    if (done.existsSync() && done.readAsStringSync().trim() == name) {
      return;
    }
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('capture merchant screens', (tester) async {
    app.main();
    await tester.pump();
    await capture(tester, '01-splash', settle: Duration.zero);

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
      await pumpUntil(tester, login, timeout: const Duration(seconds: 8));
    }

    await tester.enterText(find.byType(TextField).at(0), 'merchant@curfox.lk');
    await tester.enterText(find.byType(TextField).at(1), 'Password123');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump(const Duration(milliseconds: 300));
    await capture(tester, '02-login');

    await tester.tap(login);
    await pumpUntil(tester, dashboard);
    await pumpUntil(tester, find.text('Finance Statistics'));
    await capture(tester, '03-dashboard');

    await tester.ensureVisible(find.text('show details'));
    await tester.tap(find.text('show details'));
    await tester.pump(const Duration(milliseconds: 400));
    if (find.text('Pickup Rider Assigned').evaluate().isEmpty) {
      await tester.tap(find.text('show details'));
    }
    await pumpUntil(tester, find.text('Pickup Rider Assigned'));
    await capture(tester, '04-status-statistics');

    await tester.tap(find.byIcon(Icons.arrow_back_ios_new));
    await pumpUntil(tester, find.text('show details'));
    await pumpFor(tester, const Duration(milliseconds: 700));
    await pumpUntil(tester, find.byIcon(Icons.menu));
    await tester.tap(find.byIcon(Icons.menu));
    await tester.pump(const Duration(milliseconds: 500));
    if (find.text('Logout').evaluate().isEmpty) {
      await tester.tap(find.byIcon(Icons.menu));
      await tester.pump(const Duration(milliseconds: 500));
    }
    await pumpUntil(tester, find.text('My Orders'));
    await capture(tester, '05-menu');
    await tester.tap(find.text('My Orders').last);
    await pumpUntil(tester, find.text('Confirmed'));
    await capture(tester, '06-orders');

    await tester.tap(find.text('Confirmed'));
    await pumpUntil(tester, find.textContaining('CFC'));
    await capture(tester, '07-order-list');

    await tester.tap(find.textContaining('CFC').first);
    await pumpUntil(tester, find.text('View Order Details'));
    await capture(tester, '08-order-details');
    await tester.tap(find.byIcon(Icons.close));
    await pumpUntil(tester, find.byType(PopupMenuButton<String>));

    await tester.tap(find.byType(PopupMenuButton<String>).first);
    await pumpUntil(tester, find.text('History & remarks'));
    await tester.tap(find.text('History & remarks'));
    await pumpUntil(tester, find.text('General Remark'));
    await tester.tap(find.text('General Remark'));
    await pumpUntil(tester, find.textContaining('Stock sold out'));
    await capture(tester, '09-remarks');
    await tester.tap(find.byIcon(Icons.close));
    await pumpFor(tester, const Duration(milliseconds: 600));

    await tester.tap(find.byType(PopupMenuButton<String>).first);
    await pumpUntil(tester, find.text('Track order'));
    await pumpFor(tester, const Duration(milliseconds: 500));
    await tester.tap(find.text('Track order'));
    await tester.pump(const Duration(milliseconds: 500));
    if (find.text('Order Tracking').evaluate().isEmpty &&
        find.text('Track order').evaluate().isNotEmpty) {
      await tester.tap(find.text('Track order'));
    }
    await pumpUntil(tester, find.text('Order Tracking'));
    await pumpFor(tester, const Duration(seconds: 3));
    await capture(tester, '10-tracking');

    final client = HttpClient();
    final request = await client.postUrl(
      Uri.parse('http://127.0.0.1:8088/orders/ord-001/status'),
    );
    request.headers.contentType = ContentType.json;
    request.write('{"status":"picked_up"}');
    await request.close();
    client.close();
    await pumpFor(tester, const Duration(seconds: 9));
    await tester.tap(find.byIcon(Icons.notifications_none));
    await pumpUntil(tester, find.text('Notifications'));
    await capture(tester, '11-notifications');
  });
}
