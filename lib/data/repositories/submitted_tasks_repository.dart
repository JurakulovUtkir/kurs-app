import '../../core/api/api_client.dart';
import '../../models/submitted_task.dart';

class SubmittedTasksRepository {
  final ApiClient _client;
  SubmittedTasksRepository(this._client);

  Future<List<SubmittedTask>> list({
    String? taskId,
    String? studentId,
    int? attempt,
    num? resultMin,
    num? resultMax,
  }) async {
    final resp = await _client.dio.get(
      '/submitted-tasks',
      queryParameters: {
        if (taskId != null && taskId.isNotEmpty) 'task_id': taskId,
        if (studentId != null && studentId.isNotEmpty) 'student_id': studentId,
        'attempt': ?attempt,
        'result_min': ?resultMin,
        'result_max': ?resultMax,
      },
    );
    final data = ApiClient.unwrap(resp) as List;
    return data
        .map((e) => SubmittedTask.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<SubmittedTask> getById(String id) async {
    final resp = await _client.dio.get('/submitted-tasks/$id');
    return SubmittedTask.fromJson(
      ApiClient.unwrap(resp) as Map<String, dynamic>,
    );
  }

  Future<SubmittedTask> update(String id, Map<String, dynamic> body) async {
    final resp = await _client.dio.patch('/submitted-tasks/$id', data: body);
    return SubmittedTask.fromJson(
      ApiClient.unwrap(resp) as Map<String, dynamic>,
    );
  }

  Future<void> delete(String id) async {
    await _client.dio.delete('/submitted-tasks/$id');
  }
}
