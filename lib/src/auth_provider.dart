import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/browser_client.dart';

import 'auth_user.dart';

class AuthProvider extends ChangeNotifier {
  final BrowserClient _client = BrowserClient()
    ..withCredentials = true;

  static const String _baseUrl =
      'https://api.duffkie.com';

  AuthUser? _currentUser;
  bool _isLoading = false;
  bool _isInitialized = false;

  bool get isInitialized => _isInitialized;
  AuthUser? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  bool get isLoading => _isLoading;

  Future<void> loadSession() async {
    _isLoading = true;
    notifyListeners();

    try {
      await refreshUser();
    } catch (e) {
      debugPrint('Session check failed: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
      _isInitialized = true;
    }
  }

  Future<void> refreshUser() async {
    final response = await _client.get(
      Uri.parse('$_baseUrl/me'),
    );

    if (response.statusCode == 401) {
      await refreshToken();

      final retry = await _client.get(
        Uri.parse('$_baseUrl/me'),
      );

      if (retry.statusCode != 200) {
        _clearUser();
        throw Exception('Not authenticated');
      }

      _setUser(retry.body);
      return;
    }

    if (response.statusCode != 200) {
      throw Exception('Unable to load user');
    }

    _setUser(response.body);
  }

  Future<void> refreshToken() async {
    final response = await _client.post(
      Uri.parse('$_baseUrl/login'),
    );

    if (response.statusCode != 200) {
      _clearUser();
      throw Exception('Session expired');
    }
  }

  Future<void> logout() async {
    final response = await _client.post(
      Uri.parse('$_baseUrl/logout'),
    );

    if (response.statusCode != 200) {
      throw Exception('Logout failed');
    }

    _clearUser();
  }

  void _setUser(String body) {
    final data =
        jsonDecode(body) as Map<String, dynamic>;

    _currentUser = AuthUser.fromJson(data);

    notifyListeners();
  }

  void _clearUser() {
    _currentUser = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _client.close();
    super.dispose();
  }
}