class OrderItemDetail {
  final int? id;
  final int? orderId;
  final int foodId;
  final String name;
  final double price;
  int qty;

  OrderItemDetail({
    this.id,
    this.orderId,
    required this.foodId,
    required this.name,
    required this.price,
    this.qty = 1,
  });

  double get subtotal => price * qty;

  Map<String, dynamic> toMap(int orderId) {
    return {
      if (id != null) 'id': id,
      'order_id': orderId,
      'food_id': foodId,
      'name': name,
      'price': price,
      'qty': qty,
    };
  }

  factory OrderItemDetail.fromMap(Map<String, dynamic> map) {
    return OrderItemDetail(
      id: map['id'] as int?,
      orderId: map['order_id'] as int?,
      foodId: map['food_id'] as int,
      name: map['name'] as String,
      price: (map['price'] as num).toDouble(),
      qty: map['qty'] as int,
    );
  }
}

class OrderModel {
  final int? id;
  final int tableId;
  final String tableNumber;
  final List<OrderItemDetail> items;
  final double total;
  final DateTime createdAt;

  OrderModel({
    this.id,
    required this.tableId,
    required this.tableNumber,
    required this.items,
    required this.total,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'table_id': tableId,
      'table_number': tableNumber,
      'total': total,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory OrderModel.fromMap(Map<String, dynamic> map, List<OrderItemDetail> items) {
    return OrderModel(
      id: map['id'] as int?,
      tableId: map['table_id'] as int,
      tableNumber: map['table_number'] as String,
      total: (map['total'] as num).toDouble(),
      createdAt: DateTime.parse(map['created_at'] as String),
      items: items,
    );
  }
}
