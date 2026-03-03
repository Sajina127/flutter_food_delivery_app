class FoodItem {
  final String id;
  final String name;
  final String description;
  /// Backwards-compatible field for existing documents that store a full URL.
  final String imageUrl;
  /// Optional Firebase Storage path, e.g. `foods/burger.jpg`.
  final String? imagePath;
  final double price;
  final double rating;
  final String category;

  FoodItem({
    required this.id,
    required this.name,
    required this.description,
    required this.imageUrl,
    this.imagePath,
    required this.price,
    required this.rating,
    required this.category,
  });

  factory FoodItem.fromMap(String id, Map<String, dynamic> data) {
    return FoodItem(
      id: id,
      name: data['name'] as String? ?? '',
      description: data['description'] as String? ?? '',
      imageUrl: data['imageUrl'] as String? ?? '',
      imagePath: data['imagePath'] as String?,
      price: (data['price'] as num?)?.toDouble() ?? 0,
      rating: (data['rating'] as num?)?.toDouble() ?? 0,
      category: data['category'] as String? ?? 'Other',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'imageUrl': imageUrl,
      'imagePath': imagePath,
      'price': price,
      'rating': rating,
      'category': category,
    };
  }
}

