import 'package:flutter/material.dart';
import '../models/product.dart';

// 1. Tạo Model cho một món hàng trong giỏ (Có thêm số lượng)
class CartItem {
  final String id;
  final String name;
  final int price;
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
  // Biến _items lưu trữ danh sách các món hàng (Dùng Map để dễ tìm kiếm theo ID)
  Map<String, CartItem> _items = {};

  // Hàm lấy ra danh sách giỏ hàng
  Map<String, CartItem> get items {
    return {..._items};
  }

  // Đếm tổng số món hàng trong giỏ (để hiện lên cái icon ở màn Home)
  int get itemCount {
    return _items.length;
  }

  // Tính tổng tiền
  int get totalAmount {
    var total = 0;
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
          price: product.price,
          imageUrl: product.imageUrl,
          quantity: 1,
        ),
      );
    }
    // DÒNG QUAN TRỌNG NHẤT: Báo cho toàn bộ app biết là giỏ hàng vừa thay đổi để vẽ lại giao diện!
    notifyListeners();
  }

  // Hàm Xóa một sản phẩm khỏi giỏ hàng
  void removeItem(String productId) {
    _items.remove(productId);
    notifyListeners(); // Báo cho app vẽ lại giao diện
  }

  // Hàm dọn sạch giỏ hàng sau khi thanh toán
  void clear() {
    _items.clear();
    notifyListeners();
  }
}
