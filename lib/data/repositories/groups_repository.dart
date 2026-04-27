import '../../core/api/api_client.dart';
import '../../models/group.dart';

class GroupsRepository {
  final ApiClient _client;
  GroupsRepository(this._client);

  Future<List<Group>> list({String? search}) async {
    final resp = await _client.dio.get('/groups', queryParameters: {
      if (search != null && search.isNotEmpty) 'search': search,
    });
    final data = ApiClient.unwrap(resp) as List;
    return data.map((e) => Group.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Group> getById(String id) async {
    final resp = await _client.dio.get('/groups/$id');
    return Group.fromJson(ApiClient.unwrap(resp) as Map<String, dynamic>);
  }

  Future<Group> create({required String name, String? description}) async {
    final resp = await _client.dio.post('/groups', data: {
      'name': name,
      if (description != null && description.isNotEmpty) 'description': description,
    });
    return Group.fromJson(ApiClient.unwrap(resp) as Map<String, dynamic>);
  }

  Future<Group> update(String id, Map<String, dynamic> body) async {
    final resp = await _client.dio.patch('/groups/$id', data: body);
    return Group.fromJson(ApiClient.unwrap(resp) as Map<String, dynamic>);
  }

  Future<void> delete(String id) async {
    await _client.dio.delete('/groups/$id');
  }
}
