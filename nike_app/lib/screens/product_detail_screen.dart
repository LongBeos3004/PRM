import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../models/product.dart';

class ProductDetailScreen extends StatelessWidget {
  // 1. Khai báo biến để nhận dữ liệu
  final Product product;

  // 2. Constructor: Bắt buộc phải truyền một đối tượng Product vào khi mở màn hình này
  const ProductDetailScreen({Key? key, required this.product})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      // 3. Thanh tiêu đề phía trên (AppBar)
      appBar: AppBar(
        backgroundColor: Colors.transparent, // Nền trong suốt
        elevation: 0, // Xóa bóng mờ
        foregroundColor: Colors.black, // Màu chữ và nút quay lại là màu đen
        title: Text('Chi tiết sản phẩm', style: TextStyle(fontSize: 18)),
      ),

      // 4. Nội dung chính có thể cuộn được
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- Phần 1: Ảnh sản phẩm to bự ---
            Container(
              width: double.infinity, // Rộng full màn hình
              height: 300, // Cao 300 pixel
              color: Colors.grey[100], // Nền xám nhạt làm nổi bật giày trắng
              child: CachedNetworkImage(
                imageUrl: product.imageUrl,
                fit: BoxFit.contain, // Hiển thị trọn vẹn bức ảnh
              ),
            ),

            // --- Phần 2: Thông tin chi tiết ---
            Padding(
              padding: const EdgeInsets.all(
                20.0,
              ), // Tạo khoảng lề 20px xung quanh
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start, // Căn lề trái
                children: [
                  // Tên sản phẩm
                  Text(
                    product.name,
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 10), // Khoảng trống nhỏ 10px
                  // Giá tiền
                  Text(
                    '${product.price} đ', // Tạm thời để nguyên số, bài sau sẽ format đẹp hơn
                    style: TextStyle(
                      fontSize: 20,
                      color: Colors.redAccent,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 20),

                  // Tiêu đề Mô tả
                  Text(
                    'Mô tả sản phẩm',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 10),

                  // Nội dung mô tả
                  Text(
                    product.description,
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[800],
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),

      // 5. Nút "Thêm vào giỏ hàng" gắn chặt ở đáy màn hình
      bottomNavigationBar: Container(
        padding: EdgeInsets.all(20),
        child: ElevatedButton(
          onPressed: () {
            // 1. Dùng Provider gọi hàm addItem để nhét đôi giày này vào kho
            // listen: false nghĩa là nút bấm này chỉ ra lệnh chứ không cần vẽ lại chính nó
            Provider.of<CartProvider>(context, listen: false).addItem(product);

            // 2. Hiển thị một cái thông báo nhỏ (SnackBar) bật lên từ dưới đáy màn hình
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Đã thêm ${product.name} vào giỏ hàng! 🛒'),
                duration: Duration(seconds: 2), // Hiện 2 giây rồi tự tắt
                backgroundColor: Colors.green, // Màu xanh lá báo thành công
              ),
            );
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.black, // Nút màu đen chuẩn style Nike
            padding: EdgeInsets.symmetric(vertical: 15),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30), // Bo tròn góc nút
            ),
          ),
          child: Text(
            'Thêm vào giỏ hàng',
            style: TextStyle(fontSize: 18, color: Colors.white),
          ),
        ),
      ),
    );
  }
}
