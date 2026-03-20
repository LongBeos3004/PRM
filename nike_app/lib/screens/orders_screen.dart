import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; // THÊM DÒNG NÀY
import '../services/api_service.dart';
import '../providers/auth_provider.dart'; // THÊM DÒNG NÀY

class OrdersScreen extends StatefulWidget {
  @override
  _OrdersScreenState createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  late Future<List<dynamic>> futureOrders;

  @override
  void initState() {
    super.initState();
    // Lấy userId từ AuthProvider và gọi API lọc theo User
    final auth = Provider.of<AuthProvider>(context, listen: false);
    futureOrders = ApiService.getOrdersByUser(auth.userId ?? "");
  }

  // Hàm bổ trợ để lấy màu sắc theo trạng thái (Giữ nguyên)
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
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text(
          'Lịch sử đơn hàng',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        // Nút refresh để tải lại đơn hàng mới nhất
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: () {
              final auth = Provider.of<AuthProvider>(context, listen: false);
              setState(() {
                futureOrders = ApiService.getOrdersByUser(auth.userId ?? "");
              });
            },
          ),
        ],
      ),
      body: FutureBuilder<List<dynamic>>(
        future: futureOrders,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child: CircularProgressIndicator(color: Colors.black),
            );
          } else if (snapshot.hasError) {
            return Center(child: Text('Đã xảy ra lỗi khi tải dữ liệu.'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.history, size: 80, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'Bạn chưa có đơn hàng nào.',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          final orders = snapshot.data!;

          return ListView.builder(
            padding: EdgeInsets.all(16),
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final order = orders[index];

              // Xử lý ngày tháng an toàn
              String formattedDate = "Đang cập nhật";
              if (order['createdAt'] != null) {
                final date = DateTime.parse(order['createdAt']).toLocal();
                formattedDate =
                    '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute}';
              }

              String status = order['status'] ?? 'Pending';

              return Card(
                margin: EdgeInsets.only(bottom: 16),
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Mã đơn: ${order['_id'].toString().substring(order['_id'].length - 6).toUpperCase()}',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.black54,
                            ),
                          ),
                          Text(
                            formattedDate,
                            style: TextStyle(color: Colors.grey, fontSize: 12),
                          ),
                        ],
                      ),
                      Divider(height: 24),
                      Text(
                        'Người nhận: ${order['customerName']}',
                        style: TextStyle(fontWeight: FontWeight.w500),
                      ),
                      Text('SĐT: ${order['phone']}'),
                      Text(
                        'Địa chỉ: ${order['address']}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: 12),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // Badge trạng thái
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: _getStatusColor(status).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: _getStatusColor(status).withOpacity(0.5),
                              ),
                            ),
                            child: Text(
                              status,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: _getStatusColor(status),
                                fontSize: 12,
                              ),
                            ),
                          ),
                          Text(
                            'Tổng: ${order['totalAmount']} đ',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Colors.black,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
