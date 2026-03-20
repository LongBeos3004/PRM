import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthProvider with ChangeNotifier {
  String? _token;
  String? _username;
  String? _role;

  bool get isAuth => _token != null;
  String? get token => _token;
  String? get username => _username;
  bool get isAdmin => _role == 'admin';

  final String baseUrl = 'http://10.0.2.2:5000/api';

  // --- HÀM QUAN TRỌNG NHẤT: TỰ ĐỘNG ĐĂNG NHẬP ---
  // Gọi hàm này ngay khi App vừa khởi động để kiểm tra bộ nhớ máy
  Future<void> tryAutoLogin() async {
    final prefs = await SharedPreferences.getInstance();
    if (!prefs.containsKey('token')) return;

    _token = prefs.getString('token');
    _username = prefs.getString('username');
    _role = prefs.getString('role');

    notifyListeners(); // Cập nhật để vào thẳng HomeScreen hoặc AdminDashboard
  }

  // 1. Hàm Đăng nhập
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
        _role = data['role'] ?? 'user'; // Mặc định là user nếu server thiếu

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', _token!);
        await prefs.setString('username', _username!);
        await prefs.setString('role', _role!);

        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      print('Lỗi đăng nhập: $e');
      return false;
    }
  }

  // 2. Hàm Đăng ký (Giữ nguyên logic của bạn)
  Future<bool> register(String username, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/register'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'username': username, 'password': password}),
      );
      return response.statusCode == 201;
    } catch (e) {
      print('Lỗi đăng ký: $e');
      return false;
    }
  }

  // 3. Hàm Đăng xuất
  Future<void> logout() async {
    _token = null;
    _username = null;
    _role = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear(); // Xóa sạch bộ nhớ
    notifyListeners();
  }
}
