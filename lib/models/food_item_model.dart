class FoodItemModel {
  final String id;
  final String nameKhmer;
  final String nameEnglish;
  final double priceUsd;
  final int priceKhr;
  final String categoryId;
  final String description;
  final String iconEmoji;
  final bool isAvailable;
  final bool isFavorite;

  FoodItemModel({
    required this.id,
    required this.nameKhmer,
    required this.nameEnglish,
    required this.priceUsd,
    required this.priceKhr,
    required this.categoryId,
    this.description = '',
    this.iconEmoji = '🥩',
    this.isAvailable = true,
    this.isFavorite = false,
  });

  FoodItemModel copyWith({
    String? id,
    String? nameKhmer,
    String? nameEnglish,
    double? priceUsd,
    int? priceKhr,
    String? categoryId,
    String? description,
    String? iconEmoji,
    bool? isAvailable,
    bool? isFavorite,
  }) {
    return FoodItemModel(
      id: id ?? this.id,
      nameKhmer: nameKhmer ?? this.nameKhmer,
      nameEnglish: nameEnglish ?? this.nameEnglish,
      priceUsd: priceUsd ?? this.priceUsd,
      priceKhr: priceKhr ?? this.priceKhr,
      categoryId: categoryId ?? this.categoryId,
      description: description ?? this.description,
      iconEmoji: iconEmoji ?? this.iconEmoji,
      isAvailable: isAvailable ?? this.isAvailable,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }
}
