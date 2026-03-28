import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:nike_app/services/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthProvider with ChangeNotifier {
  String? _token;
  String? _username;
  String? _role;
  String? _userId; // Mới
  String? _phone; // Mới
  String? _email; // Mới

  bool get isAuth => _token != null;
  String? get token => _token;
  String? get username => _username;
  String? get userId => _userId; // Getter mới
  String? get userPhone => _phone; // Getter mới
  String? get userEmail => _email;
  bool get isAdmin => _role == 'admin';

  final String baseUrl = 'http://10.0.2.2:5000/api';

  Future<void> tryAutoLogin() async {
    final prefs = await SharedPreferences.getInstance();
    if (!prefs.containsKey('token')) return;

    _token = prefs.getString('token');
    _username = prefs.getString('username');
    _role = prefs.getString('role');
    _userId = prefs.getString('userId'); // Load lại
    _phone = prefs.getString('phone'); // Load lại
    _email = prefs.getString('email'); // Load lại

    notifyListeners();
  }

  Future<bool> login(String username, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'username': username, 'password': password}),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        _token = data['token'];
        _username = data['username'];
        _role = data['role'] ?? 'user';
        _userId = data['userId']; // Lưu ID từ backend
        _phone = data['phone']; // Lưu Phone
        _email = data['email']; // Lưu Email

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', _token ?? '');
        await prefs.setString('username', _username ?? '');
        await prefs.setString('role', _role ?? 'user');
        await prefs.setString('userId', _userId ?? '');
        await prefs.setString('phone', _phone ?? ''); // 🟢 Đã sửa để không bị lỗi null
        await prefs.setString('email', _email ?? ''); // 🟢 Đã sửa để không bị lỗi null

        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  // Sửa hàm Register để gửi thêm Phone và Email
  Future<bool> register(
    String username,
    String password,
    String email,
    String phone,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/register'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'username': username,
          'password': password,
          'email': email,
          'phone': phone,
        }),
      );
      return response.statusCode == 201;
    } catch (e) {
      return false;
    }
  }

  Future<void> logout() async {
    _token = null;
    _username = null;
    _role = null;
    _userId = null;
    _phone = null;
    _email = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    notifyListeners();
  }

  // Thêm vào trong class AuthProvider
  Future<bool> updateUserInfo(String newEmail, String newPhone) async {
    final success = await ApiService.updateProfile(_userId!, {
      'email': newEmail,
      'phone': newPhone,
    });

    if (success) {
      _email = newEmail;
      _phone = newPhone;

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('email', newEmail);
      await prefs.setString('phone', newPhone);

      notifyListeners();
      return true;
    }
    return false;
  }
}
