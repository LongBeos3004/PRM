import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/product.dart';
import '../services/api_service.dart';

class AddProductScreen extends StatefulWidget {
  final Product? product; // Nhận product để sửa, nếu null là thêm mới
  AddProductScreen({this.product});

  @override
  _AddProductScreenState createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final _formKey = GlobalKey<FormState>();

  // Các controller phải được khai báo ở đây để không bị lỗi đỏ
  late TextEditingController _nameController;
  late TextEditingController _priceController;
  late TextEditingController _descController;
  late TextEditingController _imageController;
  late TextEditingController _categoryController;

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Khởi tạo controller với dữ liệu cũ nếu là chế độ Sửa
    _nameController = TextEditingController(text: widget.product?.name ?? '');
    _priceController = TextEditingController(
      text: widget.product?.price.toString() ?? '',
    );
    _descController = TextEditingController(
      text: widget.product?.description ?? '',
    );
    _imageController = TextEditingController(
      text: widget.product?.imageUrl ?? '',
    );
    _categoryController = TextEditingController(
      text: widget.product?.category ?? 'Lifestyle',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _descController.dispose();
    _imageController.dispose();
    _categoryController.dispose();
    super.dispose();
  }

  Future<void> _saveProduct() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      final isEdit = widget.product != null;
      final url = isEdit
          ? '${ApiService.baseUrl}/products/${widget.product!.id}'
          : '${ApiService.baseUrl}/products';

      final bodyData = json.encode({
        'name': _nameController.text,
        'price': int.parse(_priceController.text),
        'description': _descController.text,
        'imageUrl': _imageController.text,
        'category': _categoryController.text,
        if (!isEdit) 'sizes': [39, 40, 41, 42], // Chỉ thêm size khi tạo mới
      });

      final response = await (isEdit
          ? http.put(
              Uri.parse(url),
              headers: {'Content-Type': 'application/json'},
              body: bodyData,
            )
          : http.post(
              Uri.parse(url),
              headers: {'Content-Type': 'application/json'},
              body: bodyData,
            ));

      if (response.statusCode == 200 || response.statusCode == 201) {
        Navigator.pop(context, true); // Trả về true để AdminScreen gọi setState
      } else {
        throw Exception('Lỗi phản hồi từ server');
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Lỗi: $e')));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.product == null ? 'Thêm sản phẩm' : 'Sửa sản phẩm'),
        backgroundColor: Colors.black,
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    _buildInput(_nameController, 'Tên sản phẩm'),
                    _buildInput(_priceController, 'Giá (VND)', isNumber: true),
                    _buildInput(_descController, 'Mô tả', maxLines: 3),
                    _buildInput(_imageController, 'Link ảnh'),
                    _buildInput(_categoryController, 'Danh mục'),
                    SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: _saveProduct,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        minimumSize: Size(double.infinity, 50),
                      ),
                      child: Text(
                        'LƯU SẢN PHẨM',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildInput(
    TextEditingController controller,
    String label, {
    bool isNumber = false,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(),
        ),
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        maxLines: maxLines,
        validator: (v) => v!.isEmpty ? 'Không được để trống' : null,
      ),
    );
  }
}
