import '../../../core/network/api_client.dart';
import '../domain/order_models.dart';

class OrdersRepository {
  OrdersRepository(this._client);

  final ApiClient _client;

  Future<List<MerchantOrder>> list({String? status}) async {
    final data = await _client.get(
      '/orders',
      query: {
        if (status != null && status != OrderStatus.all) 'status': status,
      },
    ) as List<dynamic>;
    final orders = data
        .map((item) => MerchantOrder.fromJson(Map<String, dynamic>.from(item as Map)))
        .toList();
    return OrderStatus.filter(orders, status);
  }

  Future<MerchantOrder> byId(String id) async {
    final data = await _client.get('/orders/$id') as Map<String, dynamic>;
    return MerchantOrder.fromJson(data);
  }

  Future<List<HistoryEvent>> history(String id) async {
    final data = await _client.get('/orders/$id/history') as List<dynamic>;
    return data
        .map((item) => HistoryEvent.fromJson(Map<String, dynamic>.from(item as Map)))
        .toList();
  }

  Future<List<HistoryEvent>> invoiceHistory(String id) async {
    final data = await _client.get('/orders/$id/invoice-history') as List<dynamic>;
    return data
        .map((item) => HistoryEvent.fromJson(Map<String, dynamic>.from(item as Map)))
        .toList();
  }

  Future<List<OrderRemark>> remarks(String id) async {
    final data = await _client.get('/orders/$id/remarks') as List<dynamic>;
    return data
        .map((item) => OrderRemark.fromJson(Map<String, dynamic>.from(item as Map)))
        .toList();
  }

  Future<OrderRemark> addRemark(String id, String remark, {String? tags}) async {
    final data = await _client.post('/orders/$id/remarks', body: {
      'remark': remark,
      'tags': tags,
    }) as Map<String, dynamic>;
    return OrderRemark.fromJson(data);
  }

  Future<MerchantOrder> updateStatus(String id, String status) async {
    final data = await _client.post('/orders/$id/status', body: {'status': status})
        as Map<String, dynamic>;
    return MerchantOrder.fromJson(data);
  }

  Future<TrackingSnapshot> tracking(String id) async {
    final data = await _client.get('/orders/$id/tracking') as Map<String, dynamic>;
    return TrackingSnapshot.fromJson(data);
  }
}
