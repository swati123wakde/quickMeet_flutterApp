import 'package:flutter/foundation.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';
import '../models/user_model.dart';

class AuthProvider with ChangeNotifier {
  User? _user;
  bool _isLoading = false;
  String _error = '';

  User? get user => _user;
  bool get isLoading => _isLoading;
  String get error => _error;
  bool get isLoggedIn => _user != null;

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = '';
    notifyListeners();

    try {
      final response = await ApiService.login(email, password);

      if (response.success && response.token != null && response.user != null) {
        _user = response.user;
        await StorageService().saveToken(response.token!);
        await StorageService().saveUser(response.user!);
        _error = '';
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _error = response.message;
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> autoLogin() async {
    final user = await StorageService().getUser();
    if (user != null) {
      _user = user;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    _user = null;
    _error = '';
    await StorageService().clearStorage();
    notifyListeners();
  }

  void clearError() {
    _error = '';
    notifyListeners();
  }
}