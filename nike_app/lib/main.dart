import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; // Import provider

import 'screens/home_screen.dart';
import 'providers/cart_provider.dart'; // Import cái kho chứa mình vừa tạo
import 'providers/auth_provider.dart';
import 'screens/login_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Dùng MultiProvider để khai báo nhiều kho chứa cùng lúc
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => AuthProvider()),
        ChangeNotifierProvider(create: (context) => CartProvider()),
      ],
      child: Consumer<AuthProvider>(
        builder: (ctx, auth, _) => MaterialApp(
          title: 'Nike App',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(primarySwatch: Colors.blue),
          // Nếu đã đăng nhập (isAuth = true) thì vào HomeScreen, ngược lại vào LoginScreen
          home: auth.isAuth ? HomeScreen() : LoginScreen(),
        ),
      ),
    );
  }
}
