import 'dart:convert';
import 'dart:io';

/// Local mock backend used by the merchant app and Postman.
/// Run with: dart run tool/mock_server.dart
Future<void> main() async {
  final store = MockStore.seeded();
  final server = await HttpServer.bind(InternetAddress.anyIPv4, 8088);
  stdout.writeln('Mock server listening on http://127.0.0.1:8088');
  await for (final request in server) {
    await _handle(request, store);
  }
}

Future<void> _handle(HttpRequest request, MockStore store) async {
  request.response.headers
    ..set('Access-Control-Allow-Origin', '*')
    ..set('Access-Control-Allow-Headers', 'Content-Type, Authorization')
    ..set('Access-Control-Allow-Methods', 'GET, POST, OPTIONS')
    ..contentType = ContentType.json;

  if (request.method == 'OPTIONS') {
    request.response.statusCode = HttpStatus.noContent;
    await request.response.close();
    return;
  }

  try {
    final body = await utf8.decoder.bind(request).join();
    final json = body.isEmpty ? <String, dynamic>{} : jsonDecode(body) as Map<String, dynamic>;
    final result = store.handle(
      request.method,
      request.uri.path,
      request.uri.queryParameters,
      json,
    );
    request.response.statusCode = result.status;
    request.response.write(jsonEncode(result.body));
  } catch (error) {
    request.response.statusCode = HttpStatus.badRequest;
    request.response.write(jsonEncode({'success': false, 'message': error.toString()}));
  }
  await request.response.close();
}

class MockResult {
  MockResult(this.status, this.body);
  final int status;
  final Map<String, dynamic> body;
}

class MockStore {
  MockStore(this.orders, this.remarks);

  final List<Map<String, dynamic>> orders;
  final Map<String, List<Map<String, dynamic>>> remarks;

  factory MockStore.seeded() {
    final orders = <Map<String, dynamic>>[];
    const statuses = [
      'draft',
      'confirmed',
      'cancelled',
      'delivered',
      'partially_delivered',
      'rescheduled',
      'failed_to_deliver',
      'pickup_rider_assigned',
      'picked_up',
    ];
    for (var i = 0; i < 27; i++) {
      final status = statuses[i % statuses.length];
      final id = 'ord-${(i + 1).toString().padLeft(3, '0')}';
      orders.add({
        'id': id,
        'waybill': 'CFC0060${(300 + i).toString()}',
        'status': status,
        'customerName': i.isEven ? 'Mr. john Deo' : 'Ms. Emma Deo',
        'customerEmail': 'john@gmail.com',
        'customerPhone': '0777678340',
        'destinationCity': 'Colombo 01',
        'destinationAddress': 'Nugegoda',
        'destinationWarehouse': 'Trans Express',
        'cod': 250 + (i * 15),
        'weightKg': 1 + (i % 4) * 0.5,
        'deliveryCharge': 180 + (i * 12.5),
        'createdAt': '02/06/2023 14:49',
        'merchantName': 'Iphone Store',
        'merchantCode': 'MC-0002',
        'pickupAddress': '280, Duplication Road, Colombo',
        'originCity': 'Nugegoda',
        'originWarehouse': 'Trans Express',
        'pickupLat': 6.8649,
        'pickupLng': 79.8997,
        'currentLat': 6.8900 + (i * 0.002),
        'currentLng': 79.8800 + (i * 0.002),
        'destinationLat': 6.9271,
        'destinationLng': 79.8612,
      });
    }

    final remarks = <String, List<Map<String, dynamic>>>{};
    for (final order in orders) {
      remarks[order['id'] as String] = [
        {
          'remarkedBy': 'Mr. John Deo',
          'remark': 'Stock sold out',
          'tags': 'No Specified Tags',
          'remarkDate': '08/06/2023 20:28',
          'readBy': 1,
        },
        {
          'remarkedBy': 'Mr. Emma Deo',
          'remark': 'Stock sold out',
          'tags': 'No Specified Tags',
          'remarkDate': '04/06/2023 20:28',
          'readBy': 2,
        },
      ];
    }
    return MockStore(orders, remarks);
  }

  MockResult handle(
    String method,
    String path,
    Map<String, String> query,
    Map<String, dynamic> body,
  ) {
    if (method == 'POST' && path == '/auth/login') {
      final email = body['email']?.toString() ?? '';
      final password = body['password']?.toString() ?? '';
      if (email == 'merchant@curfox.lk' && password == 'Password123') {
        return MockResult(200, {
          'success': true,
          'data': {
            'token': 'demo-merchant-token',
            'merchant': {'name': 'Iphone Store', 'email': email},
          },
        });
      }
      return MockResult(401, {
        'success': false,
        'message': 'Invalid email or password',
      });
    }

    if (method == 'POST' && path == '/auth/forgot-password') {
      final email = body['email']?.toString() ?? '';
      if (!email.contains('@')) {
        return MockResult(400, {'success': false, 'message': 'Enter a valid email'});
      }
      return MockResult(200, {
        'success': true,
        'data': {'message': 'Reset instructions sent'},
      });
    }

    if (method == 'GET' && path == '/dashboard/orders') {
      final charge = orders.fold<double>(
        0,
        (sum, order) => sum + (order['deliveryCharge'] as num).toDouble(),
      );
      return MockResult(200, {
        'success': true,
        'data': {
          'ordersCount': orders.length,
          'totalDeliveryCharge': charge,
        },
      });
    }

    if (method == 'GET' && path == '/dashboard/finance') {
      final invoice = orders.fold<double>(
        0,
        (sum, order) => sum + (order['cod'] as num).toDouble(),
      );
      return MockResult(200, {
        'success': true,
        'data': {
          'invoiceValue': invoice,
          'pendingInvoice': invoice * 0.28,
          'paidInvoiceValue': invoice * 0.46,
          'approvedInvoice': invoice * 0.26,
        },
      });
    }

    if (method == 'GET' && path == '/dashboard/status') {
      return MockResult(200, {'success': true, 'data': _statusStats()});
    }

    if (method == 'GET' && path == '/dashboard/buckets') {
      return MockResult(200, {'success': true, 'data': _buckets()});
    }

    if (method == 'GET' && path == '/orders') {
      final status = query['status'];
      final filtered = status == null || status.isEmpty || status == 'all'
          ? orders
          : orders.where((order) => order['status'] == status).toList();
      return MockResult(200, {'success': true, 'data': filtered});
    }

    final orderMatch = RegExp(r'^/orders/([^/]+)(.*)$').firstMatch(path);
    if (orderMatch != null) {
      final id = orderMatch.group(1)!;
      final rest = orderMatch.group(2) ?? '';
      final order = orders.cast<Map<String, dynamic>?>().firstWhere(
            (item) => item?['id'] == id,
            orElse: () => null,
          );
      if (order == null) {
        return MockResult(404, {'success': false, 'message': 'Order not found'});
      }

      if (method == 'GET' && rest.isEmpty) {
        return MockResult(200, {'success': true, 'data': order});
      }
      if (method == 'GET' && rest == '/history') {
        return MockResult(200, {
          'success': true,
          'data': [
            {
              'title': 'DELIVERED',
              'detail': 'Collected COD Rs. 250.00. Rider: Test 09 Rider',
              'actor': 'Demo Admin',
              'role': 'Super Admin',
            },
            {
              'title': 'ASSIGNED TO DESTINATION RIDER',
              'detail': 'Collected COD Rs. 250.00. Rider: Test 09 Rider',
              'actor': 'Demo Admin',
              'role': 'Super Admin',
            },
            {
              'title': 'RECEIVED TO ORIGIN WAREHOUSE',
              'detail': 'Collected COD Rs. 250.00. Rider: Test 09 Rider',
              'actor': 'Demo Admin',
              'role': 'Super Admin',
            },
          ],
        });
      }
      if (method == 'GET' && rest == '/invoice-history') {
        return MockResult(200, {
          'success': true,
          'data': [
            {
              'title': 'Approved',
              'detail': 'LKR ${order['cod']}',
              'actor': 'Demo Admin',
              'role': 'Super Admin',
            },
            {
              'title': 'Deposited',
              'detail': 'LKR ${order['cod']}',
              'actor': 'Demo Admin',
              'role': 'Super Admin',
            },
            {
              'title': 'Pending',
              'detail': 'LKR ${order['cod']}',
              'actor': 'Demo Admin',
              'role': 'Super Admin',
            },
          ],
        });
      }
      if (method == 'GET' && rest == '/remarks') {
        return MockResult(200, {'success': true, 'data': remarks[id] ?? []});
      }
      if (method == 'POST' && rest == '/remarks') {
        final text = body['remark']?.toString().trim() ?? '';
        if (text.isEmpty) {
          return MockResult(400, {'success': false, 'message': 'Remark cannot be empty'});
        }
        final created = {
          'remarkedBy': 'Merchant',
          'remark': text,
          'tags': (body['tags']?.toString().trim().isNotEmpty ?? false)
              ? body['tags'].toString()
              : 'No Specified Tags',
          'remarkDate': DateTime.now().toIso8601String(),
          'readBy': 0,
        };
        remarks.putIfAbsent(id, () => []).insert(0, created);
        return MockResult(200, {'success': true, 'data': created});
      }
      if (method == 'GET' && rest == '/tracking') {
        return MockResult(200, {
          'success': true,
          'data': {
            'orderId': id,
            'status': order['status'],
            'pickupLat': order['pickupLat'],
            'pickupLng': order['pickupLng'],
            'currentLat': order['currentLat'],
            'currentLng': order['currentLng'],
            'destinationLat': order['destinationLat'],
            'destinationLng': order['destinationLng'],
            'route': [
              [order['pickupLat'], order['pickupLng']],
              [order['currentLat'], order['currentLng']],
              [order['destinationLat'], order['destinationLng']],
            ],
          },
        });
      }
      if (method == 'POST' && rest == '/status') {
        final status = body['status']?.toString() ?? '';
        if (status.isEmpty) {
          return MockResult(400, {'success': false, 'message': 'Status is required'});
        }
        order['status'] = status;
        return MockResult(200, {'success': true, 'data': order});
      }
    }

    return MockResult(404, {'success': false, 'message': 'Route not found'});
  }

  List<Map<String, dynamic>> _statusStats() {
    const labels = {
      'pickup_rider_assigned': 'Pickup Rider Assigned',
      'picked_up': 'Picked Up',
      'confirmed': 'Confirmed',
      'cancelled': 'Cancelled',
      'delivered': 'Delivered',
      'partially_delivered': 'Partially Delivered',
      'rescheduled': 'Rescheduled',
      'failed_to_deliver': 'Failed To Deliver',
      'draft': 'Draft',
    };
    return labels.entries.map((entry) {
      final matching = orders.where((order) => order['status'] == entry.key).toList();
      final charge = matching.fold<double>(
        0,
        (sum, order) => sum + (order['deliveryCharge'] as num).toDouble(),
      );
      final ratio = orders.isEmpty ? 0 : ((matching.length / orders.length) * 100).round();
      return {
        'status': entry.key,
        'label': entry.value,
        'orderCount': matching.length,
        'deliveryCharge': charge,
        'ratio': ratio,
      };
    }).toList();
  }

  List<Map<String, dynamic>> _buckets() {
    final totalAmount = orders.fold<double>(
      0,
      (sum, order) => sum + (order['cod'] as num).toDouble(),
    );
    final buckets = <Map<String, dynamic>>[
      {
        'status': 'all',
        'label': 'All Orders',
        'count': orders.length,
        'amount': totalAmount,
      },
    ];
    const labels = {
      'draft': 'Draft',
      'confirmed': 'Confirmed',
      'cancelled': 'Cancelled',
      'delivered': 'Delivered',
      'partially_delivered': 'Partially Delivered',
      'rescheduled': 'Rescheduled',
      'failed_to_deliver': 'Failed To Deliver',
    };
    for (final entry in labels.entries) {
      final matching = orders.where((order) => order['status'] == entry.key);
      buckets.add({
        'status': entry.key,
        'label': entry.value,
        'count': matching.length,
        'amount': matching.fold<double>(
          0,
          (sum, order) => sum + (order['cod'] as num).toDouble(),
        ),
      });
    }
    return buckets;
  }
}
