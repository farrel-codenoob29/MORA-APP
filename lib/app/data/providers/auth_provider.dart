import 'package:dio/dio.dart';
import 'api_client.dart';
import '../../data/models/user.dart';

class AuthProvider {
  final _client = ApiClient().dio;

  Future<String> login({required String email, required String password}) async {
    final res = await _client.post('/auth/login', data: {
      'email': email,
      'password': password,
    });

    final token = res.headers['X-Auth-Token']?.first;
    if (token == null || token.isEmpty) {
      throw DioException(
        requestOptions: res.requestOptions,
        message: 'Token tidak ditemukan di header X-Auth-Token',
      );
    }
    return token;
  } 

  Future<void> register(Map<String, dynamic> data) async {
    await _client.post('/auth/register', data: data);
  }

  Future<UserModel> me() async {
    final res = await _client.get('/auth/me');
    final data = res.data['data'] as Map<String, dynamic>;
    return UserModel.fromJson(data);
  }

  Future<void> logout() async {
    await _client.post('/auth/logout');
  }
}