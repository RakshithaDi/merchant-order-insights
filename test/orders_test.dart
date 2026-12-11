import 'package:flutter_test/flutter_test.dart';
import 'package:merchant_order_insights/features/dashboard/domain/dashboard_models.dart';
import 'package:merchant_order_insights/features/orders/data/excel_exporter.dart';
import 'package:merchant_order_insights/features/orders/domain/order_models.dart';

MerchantOrder sample({required String id, required String status}) {
  return MerchantOrder(
    id: id,
    waybill: 'CFC0060300',
    status: status,
    customerName: 'Mr. john Deo',
    customerEmail: 'john@gmail.com',
    customerPhone: '0777678340',
    destinationCity: 'Colombo 01',
    destinationAddress: 'Nugegoda',
    destinationWarehouse: 'Trans Express',
    cod: 250,
    weightKg: 1,
    deliveryCharge: 180,
    createdAt: '02/06/2023 14:49',
    merchantName: 'Iphone Store',
    merchantCode: 'MC-0002',
    pickupAddress: '280, Duplication Road, Colombo',
    originCity: 'Nugegoda',
    originWarehouse: 'Trans Express',
    pickupLat: 6.86,
    pickupLng: 79.89,
    currentLat: 6.89,
    currentLng: 79.88,
    destinationLat: 6.92,
    destinationLng: 79.86,
  );
}

void main() {
  final orders = [
    sample(id: '1', status: OrderStatus.confirmed),
    sample(id: '2', status: OrderStatus.cancelled),
    sample(id: '3', status: OrderStatus.confirmed),
  ];

  test('filters orders by status', () {
    final confirmed = OrderStatus.filter(orders, OrderStatus.confirmed);
    expect(confirmed, hasLength(2));
    expect(OrderStatus.filter(orders, OrderStatus.all), hasLength(3));
  });

  test('maps dashboard statistics from JSON', () {
    final stats = OrderStatistics.fromJson({
      'ordersCount': 27,
      'totalDeliveryCharge': 1200.5,
    });
    expect(stats.ordersCount, 27);
    expect(formatCompact(3100), '3.1k');
  });

  test('builds an Excel workbook for the visible orders', () {
    final bytes = ExcelExporter().buildBytes(orders);
    expect(bytes, isNotEmpty);
    expect(bytes.first, 0x50); // XLSX files are zip archives starting with PK.
  });

  test('creates a remark payload shape used when adding remarks', () {
    final remark = OrderRemark.fromJson({
      'remarkedBy': 'Merchant',
      'remark': 'Call before delivery',
      'tags': 'Delivery',
      'remarkDate': '11/06/2023 20:28',
      'readBy': 0,
    });
    expect(remark.remark, 'Call before delivery');
    expect(remark.tags, 'Delivery');
  });
}
