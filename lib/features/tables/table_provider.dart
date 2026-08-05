import 'package:flutter/material.dart';
import '../../core/database/db_helper.dart';
import '../../models/table_model.dart';

class TableProvider extends ChangeNotifier {
  List<TableModel> _tables = [];
  bool _isLoading = false;

  List<TableModel> get tables => _tables;
  bool get isLoading => _isLoading;

  int get totalTables => _tables.length;
  int get availableTablesCount => _tables.where((t) => t.status == TableStatus.available).length;
  int get occupiedTablesCount => _tables.where((t) => t.status == TableStatus.occupied).length;

  TableProvider() {
    fetchTables();
  }

  Future<void> fetchTables() async {
    _isLoading = true;
    notifyListeners();

    try {
      final db = await DBHelper.instance.database;
      final maps = await db.query('restaurant_tables', orderBy: 'id ASC');
      _tables = maps.map((m) => TableModel.fromMap(m)).toList();
    } catch (e) {
      debugPrint('Error fetching tables: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addTable(String number) async {
    try {
      final db = await DBHelper.instance.database;
      final newTable = TableModel(number: number, status: TableStatus.available);
      final id = await db.insert('restaurant_tables', newTable.toMap());
      _tables.add(newTable.copyWith(id: id));
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error adding table: $e');
      return false;
    }
  }

  Future<bool> updateTableStatus(int tableId, TableStatus status, {int? orderId}) async {
    try {
      final db = await DBHelper.instance.database;
      await db.update(
        'restaurant_tables',
        {
          'status': status == TableStatus.occupied ? 'occupied' : 'available',
          'current_order_id': orderId,
        },
        where: 'id = ?',
        whereArgs: [tableId],
      );

      final index = _tables.indexWhere((t) => t.id == tableId);
      if (index != -1) {
        _tables[index] = _tables[index].copyWith(status: status, currentOrderId: orderId);
        notifyListeners();
      }
      return true;
    } catch (e) {
      debugPrint('Error updating table status: $e');
      return false;
    }
  }

  Future<bool> deleteTable(int id) async {
    try {
      final db = await DBHelper.instance.database;
      await db.delete(
        'restaurant_tables',
        where: 'id = ?',
        whereArgs: [id],
      );
      _tables.removeWhere((t) => t.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error deleting table: $e');
      return false;
    }
  }
}
