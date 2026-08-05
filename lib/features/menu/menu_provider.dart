import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../core/database/db_helper.dart';
import '../../models/food_item.dart';

class MenuProvider extends ChangeNotifier {
  List<FoodItem> _foodItems = [];
  bool _isLoading = false;
  String _searchQuery = '';
  String _selectedCategory = 'ទាំងអស់ (All)';

  List<FoodItem> get foodItems => _foodItems;
  bool get isLoading => _isLoading;
  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;

  static const List<String> categories = [
    'ទាំងអស់ (All)',
    'ស៊ុប (Soup)',
    'សាច់អាំង (Grilled Meat)',
    'ភេសជ្ជៈ (Beverages)',
    'ម្ហូបបន្ថែម (Extra Dishes)',
  ];

  static const List<String> formCategories = [
    'ស៊ុប (Soup)',
    'សាច់អាំង (Grilled Meat)',
    'ភេសជ្ជៈ (Beverages)',
    'ម្ហូបបន្ថែម (Extra Dishes)',
  ];

  MenuProvider() {
    fetchFoodItems();
  }

  Future<void> fetchFoodItems() async {
    _isLoading = true;
    notifyListeners();

    try {
      final db = await DBHelper.instance.database;
      final maps = await db.query('food_items', orderBy: 'id DESC');
      _foodItems = maps.map((m) => FoodItem.fromMap(m)).toList();
    } catch (e) {
      debugPrint('Error fetching food items: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setSearchQuery(String query) {
    _searchQuery = query.trim();
    notifyListeners();
  }

  void setSelectedCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  List<FoodItem> get filteredFoodItems {
    return _foodItems.where((item) {
      final matchesCategory = _selectedCategory == 'ទាំងអស់ (All)' || item.category == _selectedCategory;
      final matchesSearch = _searchQuery.isEmpty || item.name.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesCategory && matchesSearch;
    }).toList();
  }

  // --- CRUD Operations ---
  Future<String?> pickAndSaveImage(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final XFile? pickedFile = await picker.pickImage(source: source, imageQuality: 85);
      if (pickedFile == null) return null;

      final appDir = await getApplicationDocumentsDirectory();
      final fileName = '${DateTime.now().millisecondsSinceEpoch}${p.extension(pickedFile.path)}';
      final savedImage = await File(pickedFile.path).copy('${appDir.path}/$fileName');

      return savedImage.path;
    } catch (e) {
      debugPrint('Error picking image: $e');
      return null;
    }
  }

  Future<bool> addFoodItem(FoodItem item) async {
    try {
      final db = await DBHelper.instance.database;
      final id = await db.insert('food_items', item.toMap());
      _foodItems.insert(0, item.copyWith(id: id));
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error adding food item: $e');
      return false;
    }
  }

  Future<bool> updateFoodItem(FoodItem item) async {
    try {
      final db = await DBHelper.instance.database;
      await db.update(
        'food_items',
        item.toMap(),
        where: 'id = ?',
        whereArgs: [item.id],
      );
      final index = _foodItems.indexWhere((f) => f.id == item.id);
      if (index != -1) {
        _foodItems[index] = item;
        notifyListeners();
      }
      return true;
    } catch (e) {
      debugPrint('Error updating food item: $e');
      return false;
    }
  }

  Future<bool> deleteFoodItem(int id) async {
    try {
      final db = await DBHelper.instance.database;
      await db.delete(
        'food_items',
        where: 'id = ?',
        whereArgs: [id],
      );
      _foodItems.removeWhere((item) => item.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error deleting food item: $e');
      return false;
    }
  }
}
