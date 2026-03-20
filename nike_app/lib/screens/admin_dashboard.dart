import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; // 1. Nhớ import provider
import '../providers/auth_provider.dart'; // 2. Nhớ import auth_provider
import 'admin_screen.dart';
import 'order_admin_screen.dart';

class AdminDashboard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // Lấy instance của AuthProvider để dùng hàm logout
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text(
          'NIKE ADMIN HUB',
          style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2),
        ),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
        // --- THÊM NÚT ĐĂNG XUẤT TẠI ĐÂY ---
        actions: [
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: () {
              _showLogoutDialog(context, authProvider);
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Chào CEO,",
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text("Hôm nay bạn muốn kiểm tra gì nào?"),
                  ],
                ),
                // Hiển thị tên Admin cho chuyên nghiệp
                CircleAvatar(
                  backgroundColor: Colors.black,
                  child: Text(
                    authProvider.username?[0].toUpperCase() ?? "A",
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
            SizedBox(height: 30),

            // ... Phần GridView giữ nguyên như cũ ...
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 15,
                mainAxisSpacing: 15,
                children: [
                  _buildMenuCard(
                    context,
                    title: "KHO HÀNG",
                    icon: Icons.inventory_2_outlined,
                    color: Colors.blueAccent,
                    destination: AdminScreen(),
                  ),
                  _buildMenuCard(
                    context,
                    title: "ĐƠN HÀNG",
                    icon: Icons.shopping_bag_outlined,
                    color: Colors.orangeAccent,
                    destination: OrderAdminScreen(),
                  ),
                  _buildMenuCard(
                    context,
                    title: "KHÁCH HÀNG",
                    icon: Icons.people_outline,
                    color: Colors.greenAccent,
                    destination: null,
                  ),
                  _buildMenuCard(
                    context,
                    title: "BÁO CÁO",
                    icon: Icons.bar_chart_outlined,
                    color: Colors.purpleAccent,
                    destination: null,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Hàm hiển thị hộp thoại xác nhận đăng xuất
  void _showLogoutDialog(BuildContext context, AuthProvider auth) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Đăng xuất?'),
        content: Text('Bạn có chắc chắn muốn rời khỏi hệ thống quản trị?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Hủy')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.black),
            onPressed: () {
              Navigator.pop(ctx);
              auth.logout(); // Gọi hàm logout trong AuthProvider
              // Vì main.dart đang dùng Consumer<AuthProvider>,
              // khi logout() chạy, App sẽ tự động nhảy về LoginScreen
            },
            child: Text('Đăng xuất', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // ... Widget _buildMenuCard giữ nguyên ...
  Widget _buildMenuCard(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Color color,
    Widget? destination,
  }) {
    return InkWell(
      onTap: () {
        if (destination != null) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => destination),
          );
        } else {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text("Tính năng đang phát triển!")));
        }
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 10,
              offset: Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 50, color: color),
            SizedBox(height: 10),
            Text(
              title,
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}
