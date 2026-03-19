import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../services/api_service.dart';
import 'add_product_screen.dart';

class AdminScreen extends StatefulWidget {
  @override
  _AdminScreenState createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  // Hàm xóa sản phẩm
  Future<void> _deleteProduct(String id) async {
    final response = await http.delete(
      Uri.parse('${ApiService.baseUrl}/products/$id'),
    );

    if (response.statusCode == 200) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Da xoa san pham')));
      setState(() {}); // Load lại trang để cập nhật danh sách
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Loi khi xoa')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Quan ly kho hang'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<List<dynamic>>(
        future: ApiService.getProducts(), // Tận dụng lại hàm lấy sản phẩm cũ
        builder: (context, snapshot) {
          if (!snapshot.hasData)
            return Center(child: CircularProgressIndicator());

          final products = snapshot.data!;
          return ListView.builder(
            itemBuilder: (ctx, i) {
              final product = products[i]; // Lấy ra đối tượng sản phẩm thứ i
              return ListTile(
                leading: Image.network(
                  product.imageUrl, // Dùng dấu chấm
                  width: 50,
                  errorBuilder: (c, e, s) => Icon(Icons.image),
                ),
                title: Text(product.name), // Dùng dấu chấm
                subtitle: Text('${product.price} VND'), // Dùng dấu chấm
                trailing: IconButton(
                  icon: Icon(Icons.delete, color: Colors.red),
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: Text('Xac nhan'),
                        content: Text(
                          'Ban co chac chan muon xoa san pham nay?',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx),
                            child: Text('Huy'),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.pop(ctx);
                              // Lưu ý: Kiểm tra xem trong class Product bạn đặt tên biến là id hay _id nhé
                              _deleteProduct(product.id);
                            },
                            child: Text(
                              'Xoa',
                              style: TextStyle(color: Colors.red),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
      // Nút tròn để thêm sản phẩm mới
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.black,
        child: Icon(Icons.add, color: Colors.white),
        onPressed: () async {
          // Navigator.push trả về kết quả (true/false) khi quay lại
          final isAdded = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => AddProductScreen()),
          );

          // Nếu thêm thành công, gọi setState để danh sách tự động cập nhật
          if (isAdded == true) {
            setState(() {});
          }
        },
      ),
    );
  }
}
