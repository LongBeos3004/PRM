import 'package:flutter/material.dart';
import '../models/product.dart';

// 1. Tạo Model cho một món hàng trong giỏ
class CartItem {
  final String id;
  final String name;
  final double price; // 🟢 Sửa từ int thành double
  final String imageUrl;
  int quantity;

  CartItem({
    required this.id,
    required this.name,
    required this.price,
    required this.imageUrl,
    this.quantity = 1,
  });
}

// 2. Tạo Provider (Kho chứa) quản lý danh sách giỏ hàng
class CartProvider with ChangeNotifier {
  Map<String, CartItem> _items = {};

  Map<String, CartItem> get items {
    return {..._items};
  }

  int get itemCount {
    return _items.length;
  }

  // 🟢 Sửa kiểu trả về từ int thành double
  double get totalAmount {
    double total = 0.0; // 🟢 Sửa biến total thành double
    _items.forEach((key, cartItem) {
      total += cartItem.price * cartItem.quantity;
    });
    return total;
  }

  // Hàm Thêm sản phẩm vào giỏ
  void addItem(Product product) {
    if (_items.containsKey(product.id)) {
      // Nếu giày đã có trong giỏ -> Tăng số lượng lên 1
      _items.update(
        product.id,
        (existingCartItem) => CartItem(
          id: existingCartItem.id,
          name: existingCartItem.name,
          price: existingCartItem.price,
          imageUrl: existingCartItem.imageUrl,
          quantity: existingCartItem.quantity + 1,
        ),
      );
    } else {
      // Nếu chưa có -> Thêm mới vào giỏ
      _items.putIfAbsent(
        product.id,
        () => CartItem(
          id: product.id,
          name: product.name,
          price: product.price, // Không còn bị lỗi gán double vào int nữa
          imageUrl: product.imageUrl,
          quantity: 1,
        ),
      );
    }
    notifyListeners();
  }

  // Hàm Xóa một sản phẩm khỏi giỏ hàng
  void removeItem(String productId) {
    _items.remove(productId);
    notifyListeners();
  }

  // Hàm dọn sạch giỏ hàng sau khi thanh toán
  void clear() {
    _items.clear();
    notifyListeners();
  }
}
