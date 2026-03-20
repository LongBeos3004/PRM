import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../services/api_service.dart';

class OrderAdminScreen extends StatefulWidget {
  @override
  _OrderAdminScreenState createState() => _OrderAdminScreenState();
}

class _OrderAdminScreenState extends State<OrderAdminScreen> {
  // Hàm lấy đơn hàng từ Server
  Future<List<dynamic>> _fetchOrders() async {
    final response = await http.get(Uri.parse('${ApiService.baseUrl}/orders'));
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Lỗi khi tải đơn hàng');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Đơn hàng Nike'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<List<dynamic>>(
        future: _fetchOrders(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting)
            return Center(child: CircularProgressIndicator());

          if (!snapshot.hasData || snapshot.data!.isEmpty)
            return Center(child: Text('Chưa có đơn hàng nào.'));

          final orders = snapshot.data!;
          return ListView.builder(
            itemCount: orders.length,
            itemBuilder: (ctx, i) {
              final order = orders[i];
              return Card(
                margin: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                child: ExpansionTile(
                  leading: Icon(Icons.receipt_long, color: Colors.black),
                  title: Text(
                    order['customerName'],
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text('Tổng: ${order['totalAmount']} VND'),
                  children: [
                    Padding(
                      padding: EdgeInsets.all(15),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('📞 SĐT: ${order['phone']}'),
                          Text('📍 Địa chỉ: ${order['address']}'),
                          Divider(),
                          Text(
                            'Sản phẩm đã đặt:',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          // Hiển thị danh sách các món đồ trong đơn
                          ...(order['items'] as List).map((item) {
                            return ListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text(
                                item['productId'] != null
                                    ? item['productId']['name']
                                    : 'Sản phẩm đã bị xóa',
                              ),
                              trailing: Text(
                                'x${item['quantity']} - ${item['price']} VND',
                              ),
                            );
                          }).toList(),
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
}
