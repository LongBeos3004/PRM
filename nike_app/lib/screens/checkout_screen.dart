import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/cart_provider.dart';
import '../providers/auth_provider.dart'; 
import '../services/api_service.dart';

class CheckoutScreen extends StatefulWidget {
  @override
  _CheckoutScreenState createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      _nameController.text = auth.username ?? "";
      _phoneController.text = auth.userPhone ?? "";
    });
  }

  Future<void> _submitOrder(CartProvider cart, bool isVNPay) async {
    if (!_formKey.currentState!.validate()) return;
    
    final auth = Provider.of<AuthProvider>(context, listen: false);

    setState(() {
      _isLoading = true;
    });

    final orderData = {
      'userId': auth.userId, 
      'customerName': _nameController.text,
      'phone': _phoneController.text,
      'address': _addressController.text,
      'totalAmount': cart.totalAmount,
      'items': cart.items.values
          .map(
            (item) => {
              'productId': item.id,
              'quantity': item.quantity,
              'price': item.price,
              'size': item.size,
            },
          )
          .toList(),
    };

    // 1. Lưu hóa đơn vào Backend trước để lấy OrderID
    final String? orderId = await ApiService.createOrder(orderData);

    setState(() {
      _isLoading = false;
    });

    if (orderId != null) {
      // Lưu lại tổng tiền vì sau dòng này cart sẽ bị clear
      final double total = cart.totalAmount;
      cart.clear(); // Xóa sạch giỏ hàng

      if (isVNPay) {
        // Lấy link thanh toán mã hóa từ Server VNPay
        final String? paymentUrl = await ApiService.createVNPayUrl(orderId, total);
        
        if (paymentUrl != null) {
          final Uri url = Uri.parse(paymentUrl);
          
          // Mở trình duyệt Web (hoặc Webview hệ thống)
          if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Không thể mở cổng thanh toán VNPay!'))
            );
          }
          
          // Hiển thị Popup xác nhận hoàn thành
          showDialog(
            context: context, 
            barrierDismissible: false,
            builder: (ctx) => AlertDialog(
              title: Text('VNPay Checkout', style: TextStyle(fontWeight: FontWeight.bold)),
              content: Text('Vui lòng hoàn tất thanh toán trên Web Security của VNPay, sau đó bấm XONG để làm mới Lịch Sử Mua Hàng.'),
              actions: [
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.black),
                  onPressed: () {
                    Navigator.of(ctx).pop(); 
                    Navigator.of(context).popUntil((route) => route.isFirst); // Về trang chủ
                  },
                  child: Text('Đã Trả Tiền Xong', style: TextStyle(color: Colors.white)),
                )
              ]
            )
          );
        } else {
           ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Lỗi Server tạo link thanh toán.')));
        }

      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Đặt hàng COD thành công!'))
        );
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Hệ thống bận, không thể đặt hàng.'))
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context, listen: false);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          'Thanh Toán',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              Text(
                'Thông tin người nhận',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 16),
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: 'Họ và tên',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (value) =>
                    value!.isEmpty ? 'Vui lòng nhập tên' : null,
              ),
              SizedBox(height: 16),
              TextFormField(
                controller: _phoneController,
                decoration: InputDecoration(
                  labelText: 'Số điện thoại',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                keyboardType: TextInputType.phone,
                validator: (value) =>
                    value!.isEmpty ? 'Vui lòng nhập SĐT' : null,
              ),
              SizedBox(height: 16),
              TextFormField(
                controller: _addressController,
                decoration: InputDecoration(
                  labelText: 'Địa chỉ giao hàng',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                maxLines: 2,
                validator: (value) =>
                    value!.isEmpty ? 'Vui lòng nhập địa chỉ' : null,
              ),
              SizedBox(height: 32),
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Tổng thanh toán:', style: TextStyle(fontSize: 16)),
                    Text(
                      '${cart.totalAmount} đ',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.red[700],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 24),
              _isLoading
                  ? Center(
                      child: CircularProgressIndicator(color: Colors.black),
                    )
                  : Column(
                      children: [
                        ElevatedButton.icon(
                          icon: Icon(Icons.security, color: Colors.white),
                          label: Text(
                            'THANH TOÁN ONLINE (VNPAY)',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue[800],
                            minimumSize: Size(double.infinity, 55),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () => _submitOrder(cart, true),
                        ),
                        SizedBox(height: 12),
                        OutlinedButton.icon(
                          icon: Icon(Icons.local_shipping, color: Colors.black),
                          label: Text(
                            'NHẬN HÀNG TRẢ TIỀN (COD)',
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            minimumSize: Size(double.infinity, 55),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () => _submitOrder(cart, false),
                        ),
                      ],
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
