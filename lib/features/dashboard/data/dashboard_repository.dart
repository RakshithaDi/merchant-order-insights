import '../../../core/network/api_client.dart';
import '../domain/dashboard_models.dart';

class DashboardRepository {
  DashboardRepository(this._client);

  final ApiClient _client;

  Future<OrderStatistics> orderStatistics() async {
    final data = await _client.get('/dashboard/orders') as Map<String, dynamic>;
    return OrderStatistics.fromJson(data);
  }

  Future<FinanceStatistics> financeStatistics() async {
    final data = await _client.get('/dashboard/finance') as Map<String, dynamic>;
    return FinanceStatistics.fromJson(data);
  }

  Future<List<StatusStat>> statusStatistics() async {
    final data = await _client.get('/dashboard/status') as List<dynamic>;
    return data
        .map((item) => StatusStat.fromJson(Map<String, dynamic>.from(item as Map)))
        .toList();
  }

  Future<List<StatusBucket>> statusBuckets() async {
    final data = await _client.get('/dashboard/buckets') as List<dynamic>;
    return data
        .map((item) => StatusBucket.fromJson(Map<String, dynamic>.from(item as Map)))
        .toList();
  }
}
