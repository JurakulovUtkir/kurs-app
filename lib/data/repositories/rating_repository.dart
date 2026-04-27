import '../../core/api/api_client.dart';
import '../../models/rating.dart';

class RatingRepository {
  final ApiClient _client;
  RatingRepository(this._client);

  Future<RatingResponse> list({
    String? period,
    String? taskId,
    String? groupId,
  }) async {
    final resp = await _client.dio.get(
      '/rating',
      queryParameters: {
        if (period != null && period.isNotEmpty) 'period': period,
        if (taskId != null && taskId.isNotEmpty) 'task_id': taskId,
        if (groupId != null && groupId.isNotEmpty) 'group_id': groupId,
      },
    );
    return RatingResponse.fromJson(
      ApiClient.unwrap(resp) as Map<String, dynamic>,
    );
  }

  Future<List<AvailableTask>> availableTasks() async {
    final resp = await _client.dio.get('/rating/available-tasks');
    final data = ApiClient.unwrap(resp) as List;
    return data
        .map((e) => AvailableTask.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<dynamic>> leaderboard({int? limit}) async {
    final resp = await _client.dio.get(
      '/leaderboard',
      queryParameters: {'limit': ?limit},
    );
    final data = ApiClient.unwrap(resp);
    if (data is List) return data;
    return [];
  }
}
