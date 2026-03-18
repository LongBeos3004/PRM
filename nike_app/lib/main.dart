import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; // Import provider

import 'screens/home_screen.dart';
import 'providers/cart_provider.dart'; // Import cái kho chứa mình vừa tạo

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Bọc toàn bộ MaterialApp bằng ChangeNotifierProvider
    return ChangeNotifierProvider(
      create: (context) => CartProvider(), // Khởi tạo kho chứa Giỏ hàng
      child: MaterialApp(
        title: 'Nike App',
        debugShowCheckedModeBanner: false, // Ẩn cái chữ DEBUG xấu xí ở góc
        theme: ThemeData(primarySwatch: Colors.blue),
        home: HomeScreen(),
      ),
    );
  }
}
