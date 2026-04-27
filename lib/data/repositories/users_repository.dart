import '../../core/api/api_client.dart';
import '../../models/user.dart';

class UsersRepository {
  final ApiClient _client;
  UsersRepository(this._client);

  Future<List<User>> list({String? search, String? role, String? groupId}) async {
    final resp = await _client.dio.get('/users', queryParameters: {
      if (search != null && search.isNotEmpty) 'search': search,
      if (role != null && role.isNotEmpty) 'role': role,
      if (groupId != null && groupId.isNotEmpty) 'group_id': groupId,
    });
    final data = ApiClient.unwrap(resp) as List;
    return data.map((e) => User.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<User> getById(String id) async {
    final resp = await _client.dio.get('/users/$id');
    return User.fromJson(ApiClient.unwrap(resp) as Map<String, dynamic>);
  }

  Future<User> update(String id, Map<String, dynamic> body) async {
    final resp = await _client.dio.put('/users/$id', data: body);
    return User.fromJson(ApiClient.unwrap(resp) as Map<String, dynamic>);
  }
}
