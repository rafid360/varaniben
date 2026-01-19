import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';

class AuthService extends ChangeNotifier {
  static const String _baseUrl = 'http://103.71.47.67';
  static const String _userKey = 'current_user';

  static AuthService? _instance;
  static AuthService get instance {
    _instance ??= AuthService._();
    return _instance!;
  }

  AuthService._();

  AppUser? _currentUser;
  bool _isLoading = true;

  AppUser? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  bool get isLoading => _isLoading;
  String? get userId => _currentUser?.id;

  // Initialize - load user from storage
  Future<void> init() async {
    _isLoading = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final userJson = prefs.getString(_userKey);

      if (userJson != null) {
        final userData = json.decode(userJson);
        _currentUser = AppUser.fromJson(userData);
      }
    } catch (e) {
      debugPrint('Error loading user: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  // Request OTP
  Future<Map<String, dynamic>> requestOTP(String phone) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/api/auth/request-otp'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'phone': phone}),
      );

      final data = json.decode(response.body);

      if (response.statusCode == 200) {
        return {'success': true, 'otp': data['otp']}; // otp for testing only
      } else {
        return {'success': false, 'error': data['error'] ?? 'Failed to send OTP'};
      }
    } catch (e) {
      return {'success': false, 'error': 'Network error. Please try again.'};
    }
  }

  // Verify OTP
  Future<Map<String, dynamic>> verifyOTP(String phone, String otp) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/api/auth/verify-otp'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'phone': phone, 'otp': otp}),
      );

      final data = json.decode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        final user = AppUser.fromJson(data['user']);
        await _saveUser(user);
        return {
          'success': true,
          'user': user,
          'needsName': data['needsName'] ?? false,
        };
      } else {
        return {'success': false, 'error': data['error'] ?? 'Invalid OTP'};
      }
    } catch (e) {
      return {'success': false, 'error': 'Network error. Please try again.'};
    }
  }

  // Save user to local storage
  Future<void> _saveUser(AppUser user) async {
    _currentUser = user;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userKey, json.encode(user.toJson()));
  }

  // Update profile
  Future<Map<String, dynamic>> updateProfile(String name) async {
    if (_currentUser == null) {
      return {'success': false, 'error': 'Not logged in'};
    }

    try {
      final response = await http.put(
        Uri.parse('$_baseUrl/api/auth/profile/${_currentUser!.id}'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'name': name}),
      );

      final data = json.decode(response.body);

      if (response.statusCode == 200) {
        final user = AppUser.fromJson(data);
        await _saveUser(user);
        return {'success': true, 'user': user};
      } else {
        return {'success': false, 'error': data['error'] ?? 'Failed to update profile'};
      }
    } catch (e) {
      return {'success': false, 'error': 'Network error. Please try again.'};
    }
  }

  // Logout
  Future<void> logout() async {
    _currentUser = null;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userKey);
  }

  // Get user profile from server
  Future<void> refreshProfile() async {
    if (_currentUser == null) return;

    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/api/auth/profile/${_currentUser!.id}'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final user = AppUser.fromJson(data);
        await _saveUser(user);
      }
    } catch (e) {
      debugPrint('Error refreshing profile: $e');
    }
  }
}
