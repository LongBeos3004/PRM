import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _userController = TextEditingController();
  final _passController = TextEditingController();
  final _emailController = TextEditingController(); // Đã có
  final _phoneController = TextEditingController(); // Đã có
  bool _isLogin = true;
  bool _isLoading = false;

  // Hàm xóa trắng các ô nhập khi chuyển chế độ
  void _toggleMode() {
    setState(() {
      _isLogin = !_isLogin;
    });
    _userController.clear();
    _passController.clear();
    _emailController.clear();
    _phoneController.clear();
  }

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    final auth = Provider.of<AuthProvider>(context, listen: false);
    bool success;

    if (_isLogin) {
      success = await auth.login(_userController.text, _passController.text);
    } else {
      // Gửi đủ 4 trường thông tin lên AuthProvider
      success = await auth.register(
        _userController.text,
        _passController.text,
        _emailController.text,
        _phoneController.text,
      );
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Đăng ký thành công! Mời bạn đăng nhập.')),
        );
        setState(() => _isLogin = true); // Chuyển về màn đăng nhập
      }
    }

    setState(() => _isLoading = false);

    if (!success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Có lỗi xảy ra. Vui lòng kiểm tra lại thông tin!'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(30),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                Container(
                  padding: EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.black,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.shopping_bag_outlined,
                    size: 60,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 24),
                Text(
                  _isLogin ? 'ĐĂNG NHẬP' : 'TẠO TÀI KHOẢN',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, letterSpacing: 1.2),
                ),
                SizedBox(height: 10),
                Text(
                  _isLogin ? 'Chào mừng bạn quay lại!' : 'Bắt đầu hành trình của bạn',
                  style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                ),
                SizedBox(height: 40),

                // Ô nhập Tên tài khoản
                TextFormField(
                  controller: _userController,
                  decoration: InputDecoration(
                    labelText: 'Tên tài khoản',
                    prefixIcon: Icon(Icons.person_outline),
                    filled: true,
                    fillColor: Colors.grey[100],
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: Colors.black, width: 2),
                    ),
                  ),
                  validator: (value) =>
                      value!.isEmpty ? 'Vui lòng nhập tên tài khoản' : null,
                ),
                SizedBox(height: 20),

                // Ô nhập Mật khẩu
                TextFormField(
                  controller: _passController,
                  decoration: InputDecoration(
                    labelText: 'Mật khẩu',
                    prefixIcon: Icon(Icons.lock_outline),
                    filled: true,
                    fillColor: Colors.grey[100],
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: Colors.black, width: 2),
                    ),
                  ),
                  obscureText: true,
                  validator: (value) => value!.length < 6
                      ? 'Mật khẩu phải ít nhất 6 ký tự'
                      : null,
                ),

                // --- HIỂN THỊ THÊM KHI ĐĂNG KÝ ---
                if (!_isLogin) ...[
                  SizedBox(height: 20),
                  // Ô nhập Email
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(
                      labelText: 'Email',
                      prefixIcon: Icon(Icons.email_outlined),
                      filled: true,
                      fillColor: Colors.grey[100],
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(color: Colors.black, width: 2),
                      ),
                    ),
                    validator: (value) {
                      if (_isLogin) return null;
                      if (value!.isEmpty) return 'Vui lòng nhập Email';
                      if (!value.contains('@'))
                        return 'Email không đúng định dạng';
                      return null;
                    },
                  ),
                  SizedBox(height: 20),
                  // Ô nhập Số điện thoại
                  TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(
                      labelText: 'Số điện thoại',
                      prefixIcon: Icon(Icons.phone_android_outlined),
                      filled: true,
                      fillColor: Colors.grey[100],
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(color: Colors.black, width: 2),
                      ),
                    ),
                    validator: (value) {
                      if (_isLogin) return null;
                      if (value!.isEmpty) return 'Vui lòng nhập số điện thoại';
                      if (value.length < 10)
                        return 'Số điện thoại không hợp lệ';
                      return null;
                    },
                  ),
                ],

                // --------------------------------
                SizedBox(height: 30),
                _isLoading
                    ? CircularProgressIndicator(color: Colors.black)
                    : ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.black,
                          foregroundColor: Colors.white,
                          minimumSize: Size(double.infinity, 60),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        onPressed: _submit,
                        child: Text(
                          _isLogin ? 'ĐĂNG NHẬP' : 'ĐĂNG KÝ NGAY',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                SizedBox(height: 10),
                TextButton(
                  onPressed:
                      _toggleMode, // Sử dụng hàm chuyển chế độ đã viết ở trên
                  child: Text(
                    _isLogin
                        ? 'Chưa có tài khoản? Đăng ký ngay'
                        : 'Đã có tài khoản? Đăng nhập',
                    style: TextStyle(color: Colors.blueGrey),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
