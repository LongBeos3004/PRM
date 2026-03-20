import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../services/api_service.dart';

class OrderAdminScreen extends StatefulWidget {
  @override
  _OrderAdminScreenState createState() => _OrderAdminScreenState();
}

class _OrderAdminScreenState extends State<OrderAdminScreen> {
  // 1. Lấy danh sách đơn hàng
  Future<List<dynamic>> _fetchOrders() async {
    try {
      final response = await http.get(
        Uri.parse('${ApiService.baseUrl}/orders'),
      );
      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Không thể tải dữ liệu');
      }
    } catch (e) {
      throw Exception('Lỗi kết nối: $e');
    }
  }

  // 2. Cập nhật trạng thái đơn hàng (Kết nối với API mới update)
  Future<void> _updateStatus(String id, String newStatus) async {
    try {
      final response = await http.put(
        Uri.parse('${ApiService.baseUrl}/orders/$id/status'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'status': newStatus}),
      );

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Đã cập nhật trạng thái: $newStatus'),
            backgroundColor: Colors.green,
          ),
        );
        setState(() {}); // Load lại giao diện
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Lỗi: $e')));
    }
  }

  // 3. Xóa đơn hàng
  Future<void> _deleteOrder(String id) async {
    final response = await http.delete(
      Uri.parse('${ApiService.baseUrl}/orders/$id'),
    );
    if (response.statusCode == 200) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Đã xóa đơn hàng!')));
      setState(() {});
    }
  }

  // Hàm trả về màu sắc tương ứng với trạng thái
  Color _getStatusColor(String status) {
    switch (status) {
      case 'Pending':
        return Colors.orange;
      case 'Shipping':
        return Colors.blue;
      case 'Delivered':
        return Colors.green;
      case 'Cancelled':
        return Colors.red;
      default:
        return Colors.grey;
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
              String currentStatus = order['status'] ?? 'Pending';

              return Card(
                elevation: 3,
                margin: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                child: ExpansionTile(
                  leading: CircleAvatar(
                    backgroundColor: _getStatusColor(currentStatus),
                    child: Icon(
                      Icons.shopping_bag,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  title: Text(
                    order['customerName'] ?? 'Khách lẻ',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    '${order['totalAmount']} VND - $currentStatus',
                    style: TextStyle(
                      color: _getStatusColor(currentStatus),
                      fontWeight: FontWeight.bold,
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
                          Divider(),

                          // --- DROPDOWN CẬP NHẬT TRẠNG THÁI ---
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Đổi trạng thái:",
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              DropdownButton<String>(
                                value: currentStatus,
                                underline: Container(),
                                icon: Icon(Icons.edit, size: 18),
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
                                            color: _getStatusColor(val),
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      );
                                    }).toList(),
                                onChanged: (newVal) {
                                  if (newVal != null &&
                                      newVal != currentStatus) {
                                    _updateStatus(order['_id'], newVal);
                                  }
                                },
                              ),
                            ],
                          ),
                          Divider(),

                          Text(
                            'SẢN PHẨM ĐÃ ĐẶT:',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.grey[700],
                            ),
                          ),
                          SizedBox(height: 8),
                          ...(order['items'] as List).map((item) {
                            final product = item['productId'];
                            String pName = product is Map
                                ? (product['name'] ?? 'Sản phẩm')
                                : 'Mã: $product';
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 2),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(pName),
                                  Text(
                                    'x${item['quantity']} - ${item['price']}đ',
                                  ),
                                ],
                              ),
                            );
                          }).toList(),

                          SizedBox(height: 10),
                          Align(
                            alignment: Alignment.centerRight,
                            child: IconButton(
                              icon: Icon(
                                Icons.delete_forever,
                                color: Colors.red[300],
                              ),
                              onPressed: () => _confirmDelete(order['_id']),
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

  Widget _buildInfoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.grey),
          SizedBox(width: 8),
          Text(text),
        ],
      ),
    );
  }

  void _confirmDelete(String id) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Xác nhận xóa?'),
        content: Text('Đơn hàng này sẽ bị xóa vĩnh viễn.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Hủy')),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              _deleteOrder(id);
            },
            child: Text('Xóa', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
