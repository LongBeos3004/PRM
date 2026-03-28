import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/cart_provider.dart';
import '../providers/favorite_provider.dart';
import '../models/product.dart';

class ProductDetailScreen extends StatefulWidget {
  // 1. Khai báo biến để nhận dữ liệu
  final Product product;

  // 2. Constructor: Bắt buộc phải truyền một đối tượng Product vào khi mở màn hình này
  const ProductDetailScreen({Key? key, required this.product})
    : super(key: key);

  @override
  _ProductDetailScreenState createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  String? selectedSize;

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    return Scaffold(
      backgroundColor: Colors.white,
      extendBodyBehindAppBar: true,

      // 3. Thanh tiêu đề phía trên (AppBar)
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.black,
        title: Text('CHI TIẾT', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
        centerTitle: true,
        actions: [
          Consumer<FavoriteProvider>(
            builder: (context, fav, child) {
              final isFav = fav.isFavorite(product.id);
              return IconButton(
                icon: Icon(
                  isFav ? Icons.favorite : Icons.favorite_border,
                  color: isFav ? Colors.redAccent : Colors.black,
                ),
                onPressed: () {
                  fav.toggleFavorite(product.id);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(isFav ? 'Đã bỏ yêu thích' : 'Đã thêm ${product.name} vào mục Yêu thích'),
                      duration: Duration(seconds: 1),
                    ),
                  );
                },
              );
            },
          ),
          SizedBox(width: 8),
        ],
      ),

      // 4. Nội dung chính có thể cuộn được
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- Phần 1: Ảnh sản phẩm to bự ---
            Container(
              width: double.infinity,
              height: 450,
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(40),
                  bottomRight: Radius.circular(40),
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Hero(
                    tag: 'product-${product.id}',
                    child: CachedNetworkImage(
                      imageUrl: product.imageUrl,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
            ),

            // --- Phần 2: Thông tin chi tiết ---
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Tên sản phẩm
                  Text(
                    product.name,
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, height: 1.2),
                  ),
                  SizedBox(height: 12),
                  // Giá tiền
                  Text(
                    NumberFormat.currency(locale: 'vi_VN', symbol: 'đ').format(product.price),
                    style: TextStyle(
                      fontSize: 22,
                      color: Colors.black,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  SizedBox(height: 24),

                  // -- BỘ CHỌN SIZE QUAN TRỌNG --
                  Text(
                    'Chọn Size (Bắt buộc)',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                  ),
                  SizedBox(height: 12),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: ['38', '39', '40', '41', '42'].map((sizeStr) {
                      bool isSelected = selectedSize == sizeStr;
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            selectedSize = sizeStr;
                          });
                        },
                        child: Container(
                          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                          decoration: BoxDecoration(
                            color: isSelected ? Colors.black : Colors.white,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isSelected ? Colors.black : Colors.grey.shade300, 
                              width: 2
                            ),
                          ),
                          child: Text(
                            sizeStr,
                            style: TextStyle(
                              color: isSelected ? Colors.white : Colors.black,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  SizedBox(height: 30),

                  // Tiêu đề Mô tả
                  Text(
                    'Mô tả sản phẩm',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                  ),
                  SizedBox(height: 12),

                  // Nội dung mô tả
                  Text(
                    product.description,
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.black54,
                      height: 1.6,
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
        padding: EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Colors.grey.shade100)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              offset: Offset(0, -5),
              blurRadius: 10,
            ),
          ],
        ),
        child: SafeArea(
          child: ElevatedButton(
            onPressed: () {
              if (selectedSize == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Vui lòng chọn size bạn mong muốn!'),
                    backgroundColor: Colors.redAccent,
                  ),
                );
                return;
              }

              Provider.of<CartProvider>(context, listen: false).addItem(product, selectedSize!);

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Đã thêm ${product.name} (Size: $selectedSize) vào giỏ hàng'),
                  duration: Duration(seconds: 2),
                  backgroundColor: Colors.black87, // Trông premium hơn xanh lá
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.black,
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(vertical: 18),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.shopping_bag_outlined, size: 24),
                SizedBox(width: 10),
                Text(
                  'Thêm vào giỏ hàng',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
