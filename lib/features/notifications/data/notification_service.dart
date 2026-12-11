import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../../../firebase_options.dart';
import '../../orders/domain/order_models.dart';

/// Shows local alerts and wires Firebase when a project is configured.
class NotificationService {
  final FlutterLocalNotificationsPlugin _local = FlutterLocalNotificationsPlugin();
  bool firebaseReady = false;
  final Map<String, String> _knownStatuses = {};

  Future<void> initialize() async {
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    // Permission is requested on the first status alert so the login screen stays usable.
    const ios = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    await _local.initialize(
      settings: const InitializationSettings(android: android, iOS: ios),
    );

    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      firebaseReady = true;
      FirebaseMessaging.onMessage.listen((message) {
        final title = message.notification?.title ?? 'Order update';
        final body = message.notification?.body ?? 'An order status changed.';
        show(title, body);
      });
    } catch (_) {
      // The demo stays functional when Firebase options are not installed.
      firebaseReady = false;
    }
  }

  Future<void> show(String title, String body) async {
    await _local
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
    await _local
        .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(alert: true, badge: true, sound: true);
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'order_status',
        'Order status',
        channelDescription: 'Alerts when an order moves to a new status',
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
    );
    await _local.show(
      id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title: title,
      body: body,
      notificationDetails: details,
    );
  }

  /// Returns notices for orders whose status changed since the last check.
  List<String> detectChanges(List<MerchantOrder> orders) {
    final changes = <String>[];
    for (final order in orders) {
      final previous = _knownStatuses[order.id];
      if (previous != null && previous != order.status) {
        changes.add(
          '${order.waybill} moved to ${OrderStatus.label(order.status)}',
        );
      }
      _knownStatuses[order.id] = order.status;
    }
    return changes;
  }

  Future<void> storeExport({
    required String fileName,
    required String status,
    required int rowCount,
  }) async {
    if (!firebaseReady) return;
    try {
      await FirebaseFirestore.instance.collection('order_exports').add({
        'fileName': fileName,
        'status': status,
        'rowCount': rowCount,
        'createdAt': DateTime.now().toIso8601String(),
      });
    } catch (_) {
      // Excel sharing should still succeed if Firestore rejects the write.
    }
  }
}
