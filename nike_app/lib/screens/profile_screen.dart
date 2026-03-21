import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class ProfileScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text(
          'Hồ sơ cá nhân',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // 1. Header: Avatar & Tên
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(vertical: 30),
              color: Colors.white,
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundColor: Colors.black,
                    child: Text(
                      auth.username != null
                          ? auth.username![0].toUpperCase()
                          : "?",
                      style: TextStyle(fontSize: 40, color: Colors.white),
                    ),
                  ),
                  SizedBox(height: 15),
                  Text(
                    auth.username ?? "Khách",
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    auth.isAdmin ? "Quản trị viên" : "Thành viên",
                    style: TextStyle(color: Colors.blueGrey),
                  ),
                ],
              ),
            ),
            SizedBox(height: 10),

            // 2. Hiển thị thông tin thực tế từ AuthProvider
            _buildInfoTile(
              Icons.email_outlined,
              "Email",
              auth.userEmail ?? "Chưa cập nhật", // Lấy từ getter mới thêm
            ),
            _buildInfoTile(
              Icons.phone_android_outlined,
              "Số điện thoại",
              auth.userPhone ?? "Chưa cập nhật", // Lấy từ getter sẵn có
            ),

            SizedBox(height: 10),

            // 3. Nút chỉnh sửa
            _buildActionTile(
              context,
              Icons.edit_note_outlined,
              "Chỉnh sửa thông tin",
              () => _showEditDialog(context, auth),
            ),

            SizedBox(height: 30),

            // Nút đăng xuất (Cho tiện lợi)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: OutlinedButton.icon(
                onPressed: () => auth.logout(),
                icon: Icon(Icons.logout),
                label: Text("ĐĂNG XUẤT"),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red,
                  side: BorderSide(color: Colors.red),
                  minimumSize: Size(double.infinity, 50),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoTile(IconData icon, String label, String value) {
    return Container(
      color: Colors.white,
      child: ListTile(
        leading: Icon(icon, color: Colors.black54),
        title: Text(label, style: TextStyle(fontSize: 14, color: Colors.grey)),
        subtitle: Text(
          value,
          style: TextStyle(
            fontSize: 16,
            color: Colors.black,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildActionTile(
    BuildContext context,
    IconData icon,
    String title,
    VoidCallback onTap,
  ) {
    return Container(
      margin: EdgeInsets.only(top: 1),
      color: Colors.white,
      child: ListTile(
        onTap: onTap,
        leading: Icon(icon, color: Colors.black),
        title: Text(title),
        trailing: Icon(Icons.arrow_forward_ios, size: 16),
      ),
    );
  }

  void _showEditDialog(BuildContext context, AuthProvider auth) {
    // Gán dữ liệu hiện tại vào các ô nhập liệu
    final emailController = TextEditingController(text: auth.userEmail);
    final phoneController = TextEditingController(text: auth.userPhone);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text("Cập nhật thông tin"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: emailController,
              decoration: InputDecoration(labelText: "Email mới"),
            ),
            TextField(
              controller: phoneController,
              decoration: InputDecoration(labelText: "Số điện thoại mới"),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text("Hủy")),
          ElevatedButton(
            onPressed: () async {
              // Gọi hàm cập nhật trong Provider
              bool ok = await auth.updateUserInfo(
                emailController.text,
                phoneController.text,
              );
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    ok ? "Đã cập nhật thành công!" : "Lỗi: Không thể cập nhật",
                  ),
                ),
              );
            },
            child: Text("Lưu"),
          ),
        ],
      ),
    );
  }
}
