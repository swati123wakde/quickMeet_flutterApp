import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user_model.dart';
import '../models/auth_model.dart';

class ApiService {
  static const String baseUrl = 'https://jsonplaceholder.typicode.com';

  // For demo purposes, we'll use JSONPlaceholder and mock some data
  static final Map<String, String> _headers = {
    'Content-Type': 'application/json',
  };

  // Mock login - in real app, this would be your actual login endpoint
  static Future<AuthResponse> login(String email, String password) async {
    await Future.delayed(Duration(seconds: 2)); // Simulate API call

    // Mock response - in real app, you'd make actual HTTP request
    if (email.isNotEmpty && password.length >= 6) {
      return AuthResponse(
        success: true,
        message: 'Login successful',
        token: 'mock_jwt_token_${DateTime.now().millisecondsSinceEpoch}',
        user: User(
          id: '1',
          name: 'John Doe',
          email: email,
          avatar: 'https://i.pravatar.cc/150?img=1',
          isOnline: true,
          lastSeen: DateTime.now(),
        ),
      );
    } else {
      return AuthResponse(
        success: false,
        message: 'Invalid credentials',
      );
    }
  }

  // Get users list - using JSONPlaceholder for demo
  static Future<List<User>> getUsers() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/users'),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.asMap().entries.map((entry) {
          final index = entry.key;
          final user = entry.value;
          return User(
            id: user['id'].toString(),
            name: user['name'],
            email: user['email'],
            avatar: 'https://i.pravatar.cc/150?img=${index + 1}',
            isOnline: index % 3 == 0, // Mock online status
            lastSeen: DateTime.now().subtract(Duration(hours: index)),
          );
        }).toList();
      } else {
        throw Exception('Failed to load users');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }
}