import 'package:flutter/foundation.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';
import '../models/user_model.dart';

class UserProvider with ChangeNotifier {
  List<User> _users = [];
  bool _isLoading = false;
  String _error = '';
  bool _isOffline = false;

  List<User> get users => _users;
  bool get isLoading => _isLoading;
  String get error => _error;
  bool get isOffline => _isOffline;

  Future<void> loadUsers() async {
    _isLoading = true;
    _error = '';
    notifyListeners();

    try {
      // Try to load from API first
      final apiUsers = await ApiService.getUsers();
      _users = apiUsers;
      await StorageService().cacheUsers(apiUsers);
      _isOffline = false;
    } catch (e) {
      // If API fails, try to load from cache
      final cachedUsers = await StorageService().getCachedUsers();
      if (cachedUsers.isNotEmpty) {
        _users = cachedUsers;
        _isOffline = true;
        _error = 'Using cached data. No internet connection.';
      } else {
        _error = 'Failed to load users. Please check your connection.';
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void updateUserStatus(String userId, bool isOnline) {
    final index = _users.indexWhere((user) => user.id == userId);
    if (index != -1) {
      _users[index] = _users[index].copyWith(isOnline: isOnline);
      notifyListeners();
    }
  }

  void clearError() {
    _error = '';
    notifyListeners();
  }
}