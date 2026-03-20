import 'package:flutter/material.dart';
import 'admin_screen.dart'; // Trang quản lý sản phẩm
import 'order_admin_screen.dart'; // Trang quản lý đơn hàng

class AdminDashboard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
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
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Chào CEO,",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            Text("Hôm nay bạn muốn kiểm tra gì nào?"),
            SizedBox(height: 30),

            // Lưới các nút chức năng
            Expanded(
              child: GridView.count(
                crossAxisCount: 2, // Chia 2 cột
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
                    destination: null, // Để dành phát triển sau
                  ),
                  _buildMenuCard(
                    context,
                    title: "BÁO CÁO",
                    icon: Icons.bar_chart_outlined,
                    color: Colors.purpleAccent,
                    destination: null, // Để dành phát triển sau
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Widget con để tạo các ô bấm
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
