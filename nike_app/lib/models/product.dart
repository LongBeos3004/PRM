class Product {
  final String id;
  final String name;
  final int price;
  final String description;
  final String imageUrl;
  final List<int> sizes;
  final String category;

  Product({
    required this.id,
    required this.name,
    required this.price,
    required this.description,
    required this.imageUrl,
    required this.sizes,
    required this.category,
  });

  // Hàm "dịch" từ JSON (Node.js) sang Object Dart
  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['_id'], // MongoDB dùng _id
      name: json['name'],
      price: json['price'].toInt(),
      description: json['description'],
      imageUrl: json['imageUrl'],
      sizes: List<int>.from(json['sizes']),
      category: json['category'],
    );
  }
}
