import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product.dart';

class ApiService {
  // LƯU Ý QUAN TRỌNG:
  // - Nếu bạn dùng máy ảo Android (Emulator), dùng '10.0.2.2'
  // - Nếu dùng iOS Simulator hoặc chạy trên Web, dùng 'localhost'
  // - Nếu cắm cáp điện thoại thật, dùng địa chỉ IPv4 của máy tính (VD: 192.168.1.x)
  static const String baseUrl = 'http://10.0.2.2:5000/api';

  // Trong api_service.dart
  static Future<List<Product>> getProducts({String category = 'Tất cả', String sort = 'newest'}) async {
    final Map<String, String> queryParams = {};
    if (category != 'Tất cả') {
      queryParams['category'] = category;
    }
    queryParams['sort'] = sort;

    final uri = Uri.parse('$baseUrl/products').replace(queryParameters: queryParams);
    
    final response = await http.get(uri);
    if (response.statusCode == 200) {
      List<dynamic> body = json.decode(response.body);
      return body.map((item) => Product.fromJson(item)).toList();
    } else {
      throw "Không thể lấy danh sách sản phẩm";
    }
  }

  // Thêm hàm tạo đơn hàng
  static Future<String?> createOrder(Map<String, dynamic> orderData) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/orders'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(orderData),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = json.decode(response.body);
        return data['order']['_id']; // Trả về Order ID cục bộ
      }
      return null;
    } catch (e) {
      print('Lỗi tạo đơn hàng: $e');
      return null;
    }
  }

  // Hàm lấy danh sách đơn hàng
  static Future<List<dynamic>> getOrders() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/orders'));

      if (response.statusCode == 200) {
        // Trả về một danh sách (List) các đơn hàng dưới dạng Map
        return json.decode(response.body);
      }
      return [];
    } catch (e) {
      print('Loi lay don hang: $e');
      return [];
    }
  }

  // Hàm tạo link VNPay
  static Future<String?> createVNPayUrl(String orderId, double amount) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/vnpay/create_payment_url'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'orderId': orderId,
          'amount': amount,
        }),
      );
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['url'];
      }
      return null;
    } catch (e) {
      print('Lỗi tạo link VNPay: $e');
      return null;
    }
  }

  // Lấy đơn hàng của RIÊNG user đang đăng nhập
  static Future<List<dynamic>> getOrdersByUser(String userId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/orders/user/$userId'),
      );
      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  // Thống kê doanh thu cho Admin
  static Future<List<dynamic>> getOrderStats() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/orders/stats'));
      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
      return [];
    } catch (e) {
      print('Lỗi lấy thống kê: $e');
      return [];
    }
  }

  static Future<bool> updateProfile(
    String userId,
    Map<String, dynamic> updateData,
  ) async {
    try {
      final response = await http.put(
        Uri.parse(
          '$baseUrl/users/$userId',
        ), // Bạn cần tạo route PUT /api/users/:id bên Node.js
        headers: {'Content-Type': 'application/json'},
        body: json.encode(updateData),
      );
      return response.statusCode == 200;
    } catch (e) {
      print('Lỗi cập nhật profile: $e');
      return false;
    }
  }

  // Hàm lấy danh sách khách hàng (Users)
  static Future<List<dynamic>> getUsers() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/users'),
      ); // Thay đổi endpoint nếu cần

      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
      return [];
    } catch (e) {
      print('Lỗi lấy danh sách khách hàng: $e');
      return [];
    }
  }
}
