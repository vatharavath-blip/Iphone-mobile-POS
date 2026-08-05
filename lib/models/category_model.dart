class CategoryModel {
  final String id;
  final String nameKhmer;
  final String nameEnglish;
  final String iconName;

  CategoryModel({
    required this.id,
    required this.nameKhmer,
    required this.nameEnglish,
    this.iconName = 'restaurant',
  });
}
