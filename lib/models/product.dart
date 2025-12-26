class Product {
  final int? id;
  final String name;
  final String imagePath;
  final double price;
  final bool isFavorite;
  final String? description;
  final int? categoryId; // Field Baru

  Product({
    this.id,
    required this.name,
    required this.imagePath,
    required this.price,
    this.isFavorite = false,
    this.description,
    this.categoryId, // Field Baru
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'],
      name: json['name'],
      imagePath: json['image_path'] ?? '',
      // Pastikan konversi ke double aman (kadang API kirim int/string)
      price: double.tryParse(json['price'].toString()) ?? 0.0,
      isFavorite: json['is_favorite'] == 1 || json['is_favorite'] == true,
      description: json['description'],
      categoryId: json['category_id'], // Mapping dari Database Laravel
    );
  }
}