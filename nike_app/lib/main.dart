import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; // Import provider
import 'package:google_fonts/google_fonts.dart';

import 'screens/home_screen.dart';
import 'providers/cart_provider.dart'; // Import cái kho chứa mình vừa tạo
import 'providers/auth_provider.dart';
import 'providers/favorite_provider.dart';
import 'screens/login_screen.dart';
import 'screens/admin_dashboard.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => AuthProvider()),
        ChangeNotifierProvider(create: (context) => CartProvider()),
        ChangeNotifierProvider(create: (context) => FavoriteProvider()),
      ],
      child: Consumer<AuthProvider>(
        builder: (ctx, auth, _) => MaterialApp(
          title: 'Nike App',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            primaryColor: Colors.black,
            scaffoldBackgroundColor: Colors.grey[50], // Sạch hơn grey[100]
            colorScheme: ColorScheme.light(
              primary: Colors.black,
              secondary: Colors.orangeAccent,
            ),
            textTheme: GoogleFonts.interTextTheme(Theme.of(context).textTheme),
            appBarTheme: const AppBarTheme(
              backgroundColor: Colors.white,
              foregroundColor: Colors.black,
              elevation: 0,
              centerTitle: true,
            ),
          ),
          // LOGIC PHÂN LUỒNG MỚI TẠI ĐÂY:
          home: Consumer<AuthProvider>(
            builder: (ctx, auth, _) {
              if (auth.isAuth) {
                return auth.isAdmin ? AdminDashboard() : HomeScreen();
              }

              // Nếu chưa auth, thử tự động đăng nhập từ bộ nhớ máy
              return FutureBuilder(
                future: auth.tryAutoLogin(),
                builder: (ctx, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Scaffold(
                      body: Center(child: CircularProgressIndicator()),
                    );
                  }
                  // Sau khi kiểm tra xong, nếu vẫn không có token thì hiện Login
                  return LoginScreen();
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
