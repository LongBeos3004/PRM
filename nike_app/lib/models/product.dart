class Product {
  final String id;
  final String name;
  final double price;
  final String description;
  final String imageUrl;
  final String category; // 1. Thêm trường này

  Product({
    required this.id,
    required this.name,
    required this.price,
    required this.description,
    required this.imageUrl,
    this.category = 'Lifestyle', // Giá trị mặc định
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['_id'] ?? '',
      name: json['name'] ?? '',
      price: (json['price'] ?? 0).toDouble(),
      description: json['description'] ?? '',
      imageUrl: json['imageUrl'] ?? '',
      category: json['category'] ?? 'Lifestyle', // 2. Lấy dữ liệu từ JSON
    );
  }
}
