import '../../core/api/api_client.dart';
import '../../models/task.dart';

class TasksRepository {
  final ApiClient _client;
  TasksRepository(this._client);

  Future<List<Task>> list({
    String? groupId,
    String? title,
    DateTime? deadlineFrom,
    DateTime? deadlineTo,
  }) async {
    final resp = await _client.dio.get('/tasks', queryParameters: {
      if (groupId != null && groupId.isNotEmpty) 'group_id': groupId,
      if (title != null && title.isNotEmpty) 'title': title,
      if (deadlineFrom != null) 'deadline_from': deadlineFrom.toIso8601String(),
      if (deadlineTo != null) 'deadline_to': deadlineTo.toIso8601String(),
    });
    final data = ApiClient.unwrap(resp) as List;
    return data.map((e) => Task.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Task> getById(String id) async {
    final resp = await _client.dio.get('/tasks/$id');
    return Task.fromJson(ApiClient.unwrap(resp) as Map<String, dynamic>);
  }

  Future<Task> create({
    required String groupId,
    required String title,
    String? description,
    required int count,
    required List<String> answers,
    required DateTime deadline,
  }) async {
    final resp = await _client.dio.post('/tasks', data: {
      'group_id': groupId,
      'title': title,
      if (description != null && description.isNotEmpty) 'description': description,
      'count': count,
      'answers': answers,
      'deadline': deadline.toIso8601String(),
    });
    return Task.fromJson(ApiClient.unwrap(resp) as Map<String, dynamic>);
  }

  Future<Task> update(String id, Map<String, dynamic> body) async {
    final resp = await _client.dio.patch('/tasks/$id', data: body);
    return Task.fromJson(ApiClient.unwrap(resp) as Map<String, dynamic>);
  }

  Future<void> delete(String id) async {
    await _client.dio.delete('/tasks/$id');
  }
}
