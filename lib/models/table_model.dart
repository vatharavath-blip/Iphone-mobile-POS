enum TableStatus { available, occupied }

class TableModel {
  final int? id;
  final String number;
  final TableStatus status;
  final int? currentOrderId;

  TableModel({
    this.id,
    required this.number,
    this.status = TableStatus.available,
    this.currentOrderId,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'number': number,
      'status': status == TableStatus.occupied ? 'occupied' : 'available',
      'current_order_id': currentOrderId,
    };
  }

  factory TableModel.fromMap(Map<String, dynamic> map) {
    return TableModel(
      id: map['id'] as int?,
      number: map['number'] as String,
      status: map['status'] == 'occupied' ? TableStatus.occupied : TableStatus.available,
      currentOrderId: map['current_order_id'] as int?,
    );
  }

  TableModel copyWith({
    int? id,
    String? number,
    TableStatus? status,
    int? currentOrderId,
  }) {
    return TableModel(
      id: id ?? this.id,
      number: number ?? this.number,
      status: status ?? this.status,
      currentOrderId: currentOrderId ?? this.currentOrderId,
    );
  }
}
