import 'package:flutter/material.dart';
import '../../core/database/db_helper.dart';
import '../../models/order_model.dart';

enum DateRangeFilter { today, thisWeek, thisMonth, allTime }

class ReportProvider extends ChangeNotifier {
  List<OrderModel> _salesOrders = [];
  bool _isLoading = false;
  DateRangeFilter _selectedFilter = DateRangeFilter.today;

  List<OrderModel> get salesOrders => _salesOrders;
  bool get isLoading => _isLoading;
  DateRangeFilter get selectedFilter => _selectedFilter;

  ReportProvider() {
    fetchSalesOrders();
  }

  Future<void> fetchSalesOrders() async {
    _isLoading = true;
    notifyListeners();

    try {
      final db = await DBHelper.instance.database;
      final orderMaps = await db.query('sales_orders', orderBy: 'id DESC');

      final List<OrderModel> orders = [];
      for (var map in orderMaps) {
        final orderId = map['id'] as int;
        final itemMaps = await db.query('order_items', where: 'order_id = ?', whereArgs: [orderId]);
        final items = itemMaps.map((i) => OrderItemDetail.fromMap(i)).toList();
        orders.add(OrderModel.fromMap(map, items));
      }

      _salesOrders = orders;
    } catch (e) {
      debugPrint('Error fetching sales orders: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setFilter(DateRangeFilter filter) {
    _selectedFilter = filter;
    notifyListeners();
  }

  List<OrderModel> get filteredOrders {
    final now = DateTime.now();

    return _salesOrders.where((order) {
      final date = order.createdAt;

      switch (_selectedFilter) {
        case DateRangeFilter.today:
          return date.year == now.year && date.month == now.month && date.day == now.day;
        case DateRangeFilter.thisWeek:
          final weekAgo = now.subtract(const Duration(days: 7));
          return date.isAfter(weekAgo);
        case DateRangeFilter.thisMonth:
          return date.year == now.year && date.month == now.month;
        case DateRangeFilter.allTime:
          return true;
      }
    }).toList();
  }

  // --- Clear Sales History SQLite Action ---
  Future<bool> clearSalesHistory() async {
    try {
      final db = await DBHelper.instance.database;
      await db.transaction((txn) async {
        await txn.delete('order_items');
        await txn.delete('sales_orders');
      });

      _salesOrders.clear();
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error clearing sales history: $e');
      return false;
    }
  }

  // --- Analytics KPI Calculations ---
  double get totalSalesToday {
    final now = DateTime.now();
    return _salesOrders
        .where((o) => o.createdAt.year == now.year && o.createdAt.month == now.month && o.createdAt.day == now.day)
        .fold(0.0, (sum, o) => sum + o.total);
  }

  int get totalOrdersFiltered => filteredOrders.length;

  String get bestSellingItem {
    final Map<String, int> foodCounts = {};
    for (var order in _salesOrders) {
      for (var item in order.items) {
        foodCounts[item.name] = (foodCounts[item.name] ?? 0) + item.qty;
      }
    }

    if (foodCounts.isEmpty) return 'គ្មានព័ត៌មាន';

    var bestFood = '';
    var maxQty = 0;
    foodCounts.forEach((name, qty) {
      if (qty > maxQty) {
        maxQty = qty;
        bestFood = name;
      }
    });

    return '$bestFood ($maxQty)';
  }
}
