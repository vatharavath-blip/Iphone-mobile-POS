class FoodItem {
  final int? id;
  final String name;
  final double price;
  final String category;
  final String? imagePath;

  FoodItem({
    this.id,
    required this.name,
    required this.price,
    required this.category,
    this.imagePath,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'price': price,
      'category': category,
      'image_path': imagePath,
    };
  }

  factory FoodItem.fromMap(Map<String, dynamic> map) {
    return FoodItem(
      id: map['id'] as int?,
      name: map['name'] as String,
      price: (map['price'] as num).toDouble(),
      category: map['category'] as String,
      imagePath: map['image_path'] as String?,
    );
  }

  FoodItem copyWith({
    int? id,
    String? name,
    double? price,
    String? category,
    String? imagePath,
  }) {
    return FoodItem(
      id: id ?? this.id,
      name: name ?? this.name,
      price: price ?? this.price,
      category: category ?? this.category,
      imagePath: imagePath ?? this.imagePath,
    );
  }
}
