import 'package:flutter/material.dart';
import 'package:nike_app/services/api_service.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/auth_provider.dart';
import 'admin_screen.dart';
import 'order_admin_screen.dart';
import 'user_admin_screen.dart';

class AdminDashboard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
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
        actions: [
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: () => _showLogoutDialog(context, authProvider),
          ),
        ],
      ),
      body: SingleChildScrollView(
        // Thêm để không bị lỗi tràn màn hình
        child: Padding(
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
                      Text("Hôm nay kinh doanh thế nào rồi?"),
                    ],
                  ),
                  CircleAvatar(
                    backgroundColor: Colors.black,
                    child: Text(
                      authProvider.username?[0].toUpperCase() ?? "A",
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 25),

              // --- PHẦN THẺ THỐNG KÊ (CẬP NHẬT TỰ ĐỘNG) ---
              FutureBuilder(
                // Gọi cùng lúc 3 API để lấy danh sách Đơn hàng, Sản phẩm và Thống kê Doanh thu
                future: Future.wait([
                  ApiService.getOrders(), // Kết quả nằm ở vị trí thứ 0
                  ApiService.getProducts(), // Kết quả nằm ở vị trí thứ 1
                  ApiService.getOrderStats(), // Nhóm thứ 2
                ]),
                builder: (context, AsyncSnapshot<List<dynamic>> snapshot) {
                  // Đang tải dữ liệu thì hiện vòng xoay nhỏ
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 20.0),
                      child: Center(
                        child: CircularProgressIndicator(color: Colors.black),
                      ),
                    );
                  }

                  // Nếu có lỗi mạng hoặc lỗi API
                  if (snapshot.hasError) {
                    return Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        'Lỗi tải dữ liệu: ${snapshot.error}',
                        style: TextStyle(color: Colors.red),
                      ),
                    );
                  }

                  // Khởi tạo biến đếm
                  int ordersCount = 0;
                  int productsCount = 0;
                  List<dynamic> rawStats = [];

                  // Nếu có dữ liệu trả về, lấy độ dài (length) của danh sách
                  if (snapshot.hasData) {
                    ordersCount =
                        (snapshot.data![0] as List).length; // Đếm số đơn hàng
                    productsCount =
                        (snapshot.data![1] as List).length; // Đếm số sản phẩm
                    rawStats = snapshot.data![2] as List<dynamic>;
                  }

                  return Column(
                    children: [
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _buildStatCard(
                              "ĐƠN HÀNG",
                              "$ordersCount", // Truyền biến số lượng vào đây
                              Icons.shopping_cart,
                              Colors.orange,
                            ),
                            SizedBox(width: 12),
                            _buildStatCard(
                              "SẢN PHẨM",
                              "$productsCount", // Truyền biến số lượng vào đây
                              Icons.inventory,
                              Colors.blue,
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 25),
                      _buildRevenueChart(rawStats),
                    ],
                  );
                },
              ),

              SizedBox(height: 30),
              Text(
                "QUẢN LÝ HỆ THỐNG",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[600],
                ),
              ),
              SizedBox(height: 15),

              // GridView dùng nội dung cố định nên để trong Container có chiều cao hoặc dùng shrinkWrap
              GridView.count(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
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
                    destination: UserAdminScreen(),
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
            ],
          ),
        ),
      ),
    );
  }

  // Widget Thẻ thống kê
  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      width: 140,
      padding: EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 5)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 28),
          SizedBox(height: 10),
          Text(
            title,
            style: TextStyle(
              color: Colors.grey,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            value,
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
        ],
      ),
    );
  }

  void _showLogoutDialog(BuildContext context, AuthProvider auth) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Đăng xuất?'),
        content: Text('Bạn có chắc muốn rời khỏi bảng điều khiển?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Hủy')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.black),
            onPressed: () {
              Navigator.pop(ctx);
              auth.logout();
            },
            child: Text('Đăng xuất', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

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
            Icon(icon, size: 45, color: color),
            SizedBox(height: 10),
            Text(
              title,
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRevenueChart(List<dynamic> stats) {
    if (stats.isEmpty) return SizedBox.shrink();

    double maxRevenue = 0;
    List<BarChartGroupData> barGroups = [];

    for (int i = 0; i < stats.length; i++) {
      final s = stats[i];
      final double revenue = (s['totalRevenue'] ?? 0).toDouble();
      if (revenue > maxRevenue) maxRevenue = revenue;

      barGroups.add(
        BarChartGroupData(
          x: i,
          barRods: [
            BarChartRodData(
              toY: revenue,
              color: Colors.black,
              width: 16,
              borderRadius: BorderRadius.circular(4),
              backDrawRodData: BackgroundBarChartRodData(
                show: true,
                toY: maxRevenue * 1.2,
                color: Colors.grey[200],
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      height: 250,
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: Offset(0, 5),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Doanh thu 7 ngày',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          SizedBox(height: 20),
          Expanded(
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: maxRevenue * 1.2 == 0 ? 1000 : maxRevenue * 1.2,
                barGroups: barGroups,
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        if (value.toInt() >= stats.length) return SizedBox.shrink();
                        String dateStr = stats[value.toInt()]['_id'].toString();
                        String dayMonth = dateStr.length >= 5 ? dateStr.substring(dateStr.length - 5) : dateStr;
                        return Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: Text(dayMonth.replaceAll('-', '/'), style: TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.bold)),
                        );
                      },
                    ),
                  ),
                ),
                gridData: FlGridData(show: false),
                barTouchData: BarTouchData(
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipColor: (_) => Colors.black87,
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      return BarTooltipItem(
                        '${rod.toY.toInt()} đ',
                        TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
