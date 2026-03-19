import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthProvider with ChangeNotifier {
  String? _token;
  String? _username;
  String? _role;

  // Kiểm tra xem đã có token chưa (đã đăng nhập chưa)
  bool get isAuth => _token != null;
  String? get token => _token;
  String? get username => _username;

  // Kiểm tra xem tài khoản này có phải Admin không
  bool get isAdmin => _role == 'admin';

  // Địa chỉ server Node.js của bạn
  final String baseUrl =
      'http://10.0.2.2:5000/api'; // Đổi thành 10.0.2.2 nếu dùng máy ảo Android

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
        _role = data['role'];

        // Lưu thông tin vào bộ nhớ tạm của điện thoại
        final prefs = await SharedPreferences.getInstance();
        prefs.setString('token', _token!);
        prefs.setString('username', _username!);
        prefs.setString('role', _role!);

        notifyListeners(); // Báo cho toàn App cập nhật giao diện
        return true;
      }
      return false;
    } catch (e) {
      print('Loi dang nhap: $e');
      return false;
    }
  }

  // 2. Hàm Đăng ký
  Future<bool> register(String username, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/register'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'username': username, 'password': password}),
      );

      // Node.js trả về 201 Created là thành công
      if (response.statusCode == 201) {
        return true;
      }
      return false;
    } catch (e) {
      print('Loi dang ky: $e');
      return false;
    }
  }

  // 3. Hàm Đăng xuất
  Future<void> logout() async {
    _token = null;
    _username = null;
    _role = null;

    // Xóa dữ liệu trong bộ nhớ điện thoại
    final prefs = await SharedPreferences.getInstance();
    prefs.clear();

    notifyListeners();
  }
}
