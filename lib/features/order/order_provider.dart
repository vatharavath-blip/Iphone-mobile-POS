import 'package:flutter/material.dart';
import '../../core/database/db_helper.dart';
import '../../models/food_item.dart';
import '../../models/order_model.dart';
import '../../models/table_model.dart';

class OrderProvider extends ChangeNotifier {
  final Map<int, List<OrderItemDetail>> _tableCarts = {}; // tableId -> items

  List<OrderItemDetail> getCartForTable(int tableId) {
    return _tableCarts[tableId] ?? [];
  }

  double getCartTotalForTable(int tableId) {
    final items = getCartForTable(tableId);
    return items.fold(0.0, (sum, item) => sum + item.subtotal);
  }

  void addToCart(int tableId, FoodItem food) {
    if (!_tableCarts.containsKey(tableId)) {
      _tableCarts[tableId] = [];
    }

    final cart = _tableCarts[tableId]!;
    final index = cart.indexWhere((i) => i.foodId == food.id);

    if (index != -1) {
      cart[index].qty += 1;
    } else {
      cart.add(OrderItemDetail(
        foodId: food.id!,
        name: food.name,
        price: food.price,
        qty: 1,
      ));
    }

    notifyListeners();
  }

  void updateQuantity(int tableId, int foodId, int delta) {
    if (!_tableCarts.containsKey(tableId)) return;
    final cart = _tableCarts[tableId]!;
    final index = cart.indexWhere((i) => i.foodId == foodId);

    if (index != -1) {
      cart[index].qty += delta;
      if (cart[index].qty <= 0) {
        cart.removeAt(index);
      }
      notifyListeners();
    }
  }

  void clearCart(int tableId) {
    _tableCarts.remove(tableId);
    notifyListeners();
  }

  // --- SQLite Checkout Order Action ---
  Future<int?> checkoutOrder({
    required TableModel table,
    required double total,
  }) async {
    final items = getCartForTable(table.id!);
    if (items.isEmpty) return null;

    try {
      final db = await DBHelper.instance.database;

      final orderId = await db.transaction((txn) async {
        // 1. Insert Sales Order record
        final oId = await txn.insert('sales_orders', {
          'table_id': table.id,
          'table_number': table.number,
          'total': total,
          'created_at': DateTime.now().toIso8601String(),
        });

        // 2. Insert Order Item details
        for (var item in items) {
          await txn.insert('order_items', item.toMap(oId));
        }

        // 3. Update Table Status to Available & clear current_order_id
        await txn.update(
          'restaurant_tables',
          {
            'status': 'available',
            'current_order_id': null,
          },
          where: 'id = ?',
          whereArgs: [table.id],
        );

        return oId;
      });

      // Clear local cart for table
      clearCart(table.id!);
      notifyListeners();

      return orderId;
    } catch (e) {
      debugPrint('Error during SQLite checkout: $e');
      return null;
    }
  }
}
