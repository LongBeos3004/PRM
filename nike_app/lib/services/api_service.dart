import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product.dart';

class ApiService {
  // LƯU Ý QUAN TRỌNG:
  // - Nếu bạn dùng máy ảo Android (Emulator), dùng '10.0.2.2'
  // - Nếu dùng iOS Simulator hoặc chạy trên Web, dùng 'localhost'
  // - Nếu cắm cáp điện thoại thật, dùng địa chỉ IPv4 của máy tính (VD: 192.168.1.x)
  static const String baseUrl = 'http://10.0.2.2:5000/api';

  static Future<List<Product>> getProducts() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/products'));

      if (response.statusCode == 200) {
        // Dịch cục JSON thành List
        List jsonResponse = json.decode(response.body);
        // Map từng phần tử trong List thành object Product
        return jsonResponse.map((item) => Product.fromJson(item)).toList();
      } else {
        throw Exception('Lỗi server: Không thể tải sản phẩm');
      }
    } catch (e) {
      throw Exception('Lỗi kết nối: $e');
    }
  }

  // Thêm hàm tạo đơn hàng
  static Future<bool> createOrder(Map<String, dynamic> orderData) async {
    try {
      final response = await http.post(
        Uri.parse(
          '$baseUrl/orders',
        ), // API route bên Node.js (bạn cần tạo route này sau)
        headers: {'Content-Type': 'application/json'},
        body: json.encode(orderData),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return true;
      }
      return false;
    } catch (e) {
      print('Lỗi tạo đơn hàng: $e');
      return false;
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
}
