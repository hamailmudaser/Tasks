import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/api_service.dart';
import '../services/local_store.dart';

class AuthProvider extends ChangeNotifier {
  bool _loggedIn = false;
  String? _token;
  String? _userId;
  late ApiService api;
  final LocalStore local = LocalStore();

  bool get isLoggedIn => _loggedIn;
  String? get token => _token;
  String? get userId => _userId;

  Future<void> init() async {
    await local.init();
    final baseUrl = local.getBaseUrl();
    api = ApiService(baseUrl);

    final prefs = await SharedPreferences.getInstance();
    _loggedIn = prefs.getBool('isLoggedIn') ?? false;
    _token = prefs.getString('token');
    _userId = prefs.getString('userId');
    api.setToken(_token);
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    final res = await api.login(email, password);
    final prefs = await SharedPreferences.getInstance();
    _token = res['token'] as String;
    _userId = (res['user'] as Map)['id'] as String;
    _loggedIn = true;
    await prefs.setBool('isLoggedIn', true);
    await prefs.setString('token', _token!);
    await prefs.setString('userId', _userId!);
    api.setToken(_token);
    notifyListeners();
    return true;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLoggedIn', false);
    await prefs.remove('token');
    await prefs.remove('userId');
    _loggedIn = false;
    _token = null;
    _userId = null;
    api.setToken(null);
    notifyListeners();
  }
}
