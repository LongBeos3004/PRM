import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../services/api_service.dart';

class OrderAdminScreen extends StatefulWidget {
  @override
  _OrderAdminScreenState createState() => _OrderAdminScreenState();
}

class _OrderAdminScreenState extends State<OrderAdminScreen> {
  // 1. Hàm lấy đơn hàng từ Server
  Future<List<dynamic>> _fetchOrders() async {
    try {
      final response = await http.get(
        Uri.parse('${ApiService.baseUrl}/orders'),
      );
      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Không thể tải dữ liệu từ server');
      }
    } catch (e) {
      throw Exception('Lỗi kết nối: $e');
    }
  }

  // 2. Hàm xóa đơn hàng
  Future<void> _deleteOrder(String id) async {
    final response = await http.delete(
      Uri.parse('${ApiService.baseUrl}/orders/$id'),
    );
    if (response.statusCode == 200) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Đã xóa đơn hàng!')));
      setState(() {}); // Load lại danh sách
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Lỗi khi xóa đơn hàng')));
    }
  }

  //3. hàm câp nhat trang thai
  Future<void> _updateStatus(String id, String newStatus) async {
    try {
      final response = await http.put(
        Uri.parse('${ApiService.baseUrl}/orders/$id/status'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'status': newStatus}),
      );
      if (response.statusCode == 200) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Đã chuyển thành: $newStatus')));
        setState(() {}); // Làm mới danh sách
      }
    } catch (e) {
      print("Lỗi update: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'QUẢN LÝ ĐƠN HÀNG',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: FutureBuilder<List<dynamic>>(
        future: _fetchOrders(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting)
            return Center(
              child: CircularProgressIndicator(color: Colors.black),
            );

          if (snapshot.hasError)
            return Center(child: Text('Lỗi: ${snapshot.error}'));

          if (!snapshot.hasData || snapshot.data!.isEmpty)
            return Center(child: Text('Chưa có đơn hàng nào.'));

          final orders = snapshot.data!;
          return ListView.builder(
            itemCount: orders.length,
            itemBuilder: (ctx, i) {
              final order = orders[i];
              return Card(
                elevation: 3,
                margin: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                child: ExpansionTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.black,
                    child: Icon(Icons.person, color: Colors.white, size: 20),
                  ),
                  title: Text(
                    order['customerName'] ?? 'Khách vãng lai',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    'Tổng: ${order['totalAmount']} VND',
                    style: TextStyle(
                      color: Colors.green,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  children: [
                    Padding(
                      padding: EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildInfoRow(Icons.phone, 'SĐT: ${order['phone']}'),
                          _buildInfoRow(
                            Icons.location_on,
                            'Địa chỉ: ${order['address']}',
                          ),
                          Divider(height: 30),
                          Row(
                            children: [
                              Text(
                                "Trạng thái: ",
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              SizedBox(width: 10),
                              DropdownButton<String>(
                                value:
                                    [
                                      'Pending',
                                      'Shipping',
                                      'Delivered',
                                      'Cancelled',
                                    ].contains(order['status'])
                                    ? order['status']
                                    : 'Pending',
                                items:
                                    [
                                      'Pending',
                                      'Shipping',
                                      'Delivered',
                                      'Cancelled',
                                    ].map((String val) {
                                      return DropdownMenuItem(
                                        value: val,
                                        child: Text(
                                          val,
                                          style: TextStyle(
                                            color: val == 'Delivered'
                                                ? Colors.green
                                                : (val == 'Cancelled'
                                                      ? Colors.red
                                                      : Colors.blue),
                                          ),
                                        ),
                                      );
                                    }).toList(),
                                onChanged: (newVal) =>
                                    _updateStatus(order['_id'], newVal!),
                              ),
                            ],
                          ),
                          Divider(height: 30),
                          Text(
                            'CHI TIẾT SẢN PHẨM:',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                              color: Colors.grey[700],
                            ),
                          ),
                          SizedBox(height: 10),

                          // --- ĐOẠN SỬA LỖI STRING INDEX TẠI ĐÂY ---
                          ...(order['items'] as List).map((item) {
                            final productData = item['productId'];
                            String productName = 'Sản phẩm đã bị xóa';

                            // Kiểm tra xem productId là Map hay String để tránh lỗi crash
                            if (productData != null) {
                              if (productData is Map) {
                                productName =
                                    productData['name'] ?? 'Không rõ tên';
                              } else {
                                productName =
                                    'Mã SP: $productData'; // Nếu là String ID
                              }
                            }

                            return ListTile(
                              contentPadding: EdgeInsets.zero,
                              dense: true,
                              title: Text(
                                productName,
                                style: TextStyle(fontWeight: FontWeight.w500),
                              ),
                              trailing: Text(
                                'x${item['quantity']} - ${item['price']} VND',
                              ),
                            );
                          }).toList(),

                          Divider(),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton.icon(
                              onPressed: () => _confirmDelete(order['_id']),
                              icon: Icon(
                                Icons.delete_outline,
                                color: Colors.red,
                              ),
                              label: Text(
                                'Xóa đơn',
                                style: TextStyle(color: Colors.red),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  // Widget hiển thị dòng thông tin phụ
  Widget _buildInfoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.grey),
          SizedBox(width: 8),
          Text(text, style: TextStyle(fontSize: 14)),
        ],
      ),
    );
  }

  // Popup xác nhận xóa
  void _confirmDelete(String id) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Xác nhận xóa?'),
        content: Text('Hành động này không thể hoàn tác.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Hủy')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              Navigator.pop(ctx);
              _deleteOrder(id);
            },
            child: Text('Xóa', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
