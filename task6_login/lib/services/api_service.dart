import 'package:dio/dio.dart';

class ApiService {
  final Dio _dio;
  String? _token;

  ApiService(String baseUrl)
      : _dio = Dio(BaseOptions(
          baseUrl: baseUrl,
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 10),
          headers: {'content-type': 'application/json'},
        ));

  void setToken(String? token) {
    _token = token;
  }

  Options _authOpts() {
    return Options(headers: {
      if (_token != null) 'Authorization': 'Bearer $_token',
    });
  }

  Future<Map<String, dynamic>> register(String email, String password) async {
    final res = await _dio.post('/auth/register', data: {'email': email, 'password': password});
    return Map<String, dynamic>.from(res.data as Map);
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    final res = await _dio.post('/auth/login', data: {'email': email, 'password': password});
    return Map<String, dynamic>.from(res.data as Map);
  }

  Future<List<Map<String, dynamic>>> listTasks() async {
    final res = await _dio.get('/tasks', options: _authOpts());
    final data = (res.data as Map)['tasks'] as List;
    return data.cast<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<Map<String, dynamic>> createTask(Map<String, dynamic> body) async {
    final res = await _dio.post('/tasks', data: body, options: _authOpts());
    return Map<String, dynamic>.from((res.data as Map)['task'] as Map);
  }

  Future<Map<String, dynamic>> updateTask(String id, Map<String, dynamic> body) async {
    final res = await _dio.put('/tasks/$id', data: body, options: _authOpts());
    return Map<String, dynamic>.from((res.data as Map)['task'] as Map);
  }

  Future<void> deleteTask(String id) async {
    await _dio.delete('/tasks/$id', options: _authOpts());
  }

  Future<Map<String, dynamic>> sync(int since, List<Map<String, dynamic>> changes) async {
    final res = await _dio.post('/sync', data: {'since': since, 'changes': changes}, options: _authOpts());
    return Map<String, dynamic>.from(res.data as Map);
  }
}
