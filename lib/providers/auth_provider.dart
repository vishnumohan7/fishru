import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fishru/services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService;
  AuthProvider({AuthService? authService}) : _authService = authService ?? AuthService();

  String? _token;
  bool _loading = false;
  String? _error;

  String? get token => _token;
  bool get isLoggedIn => _token != null && _token!.isNotEmpty;
  bool get loading => _loading;
  String? get error => _error;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('customer_access_token');
    notifyListeners();
  }

  Future<void> login(String email, String password) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final token = await _authService.login(email: email, password: password);
      _token = token;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('customer_access_token', token);
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> signup({required String email, required String password, String? firstName, String? lastName}) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final token = await _authService.signup(email: email, password: password, firstName: firstName, lastName: lastName);
      _token = token;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('customer_access_token', token);
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> forgotPassword(String email) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      await _authService.forgotPassword(email);
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    _token = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('customer_access_token');
    notifyListeners();
  }
}
