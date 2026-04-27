import '../../core/api/api_client.dart';
import '../../models/analytics.dart';

class AnalyticsRepository {
  final ApiClient _client;
  AnalyticsRepository(this._client);

  Future<AdminStats> getStats({String? groupId}) async {
    final resp = await _client.dio.get('/analytics', queryParameters: {
      if (groupId != null && groupId.isNotEmpty) 'group_id': groupId,
    });
    return AdminStats.fromJson(ApiClient.unwrap(resp) as Map<String, dynamic>);
  }
}
