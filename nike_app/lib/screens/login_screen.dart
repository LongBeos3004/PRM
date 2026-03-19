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
  bool _isLogin = true; // Biến để biết đang ở chế độ Đăng nhập hay Đăng ký
  bool _isLoading = false;

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    final auth = Provider.of<AuthProvider>(context, listen: false);
    bool success;

    if (_isLogin) {
      success = await auth.login(_userController.text, _passController.text);
    } else {
      success = await auth.register(_userController.text, _passController.text);
      if (success) {
        // Đăng ký xong thì chuyển sang Đăng nhập luôn cho tiện
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Dang ky thanh cong, mời ban dang nhap')),
        );
        setState(() {
          _isLogin = true;
          _isLoading = false;
        });
        return;
      }
    }

    setState(() => _isLoading = false);

    if (!success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Da co loi xay ra, vui long thu lai')),
      );
    }
    // Nếu thành công, MaterialApp ở main.dart sẽ tự nhận diện và chuyển trang (mình sẽ làm ở Bước 2)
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
                Text(
                  _isLogin ? 'DANG NHAP' : 'DANG KY',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 40),
                TextFormField(
                  controller: _userController,
                  decoration: InputDecoration(
                    labelText: 'Ten tai khoan',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) =>
                      value!.isEmpty ? 'Vui long nhap ten' : null,
                ),
                SizedBox(height: 20),
                TextFormField(
                  controller: _passController,
                  decoration: InputDecoration(
                    labelText: 'Mat khau',
                    border: OutlineInputBorder(),
                  ),
                  obscureText: true,
                  validator: (value) => value!.length < 6
                      ? 'Mat khau phai it nhat 6 ky tu'
                      : null,
                ),
                SizedBox(height: 30),
                _isLoading
                    ? CircularProgressIndicator()
                    : ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.black,
                          minimumSize: Size(double.infinity, 50),
                        ),
                        onPressed: _submit,
                        child: Text(
                          _isLogin ? 'DANG NHAP' : 'DANG KY',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                TextButton(
                  onPressed: () => setState(() => _isLogin = !_isLogin),
                  child: Text(
                    _isLogin
                        ? 'Chua co tai khoan? Dang ky ngay'
                        : 'Da co tai khoan? Dang nhap',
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
