class Product {
  final int id;
  final String name;
  final double price;
  final String description;
  final String? imageUrl;

  Product(
      {required this.id,
      required this.name,
      required this.price,
      required this.description,
      this.imageUrl});

  factory Product.fromMap(Map<String, dynamic> m) => Product(
        id: m['id'],
        name: m['name'],
        price: (m['price'] is String)
            ? double.tryParse(m['price']) ?? 0.0
            : (m['price'] as num).toDouble(),
        description: m['description'] ?? '',
        imageUrl: m['image_url'] as String?,
      );
}
