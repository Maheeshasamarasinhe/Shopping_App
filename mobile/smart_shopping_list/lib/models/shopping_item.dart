enum Priority { low, medium, high, urgent }

class ShoppingItem {
  final String id;
  final String listId;
  final String name;
  final int quantity;
  final String? unit;
  final double? estimatedPrice;
  final double? actualPrice;
  final bool isCompleted;
  final String? notes;
  final Priority priority;
  final String? categoryId;
  final String? barcode;
  final String? imageUrl;
  final String? addedBy;
  final DateTime createdAt;
  final DateTime updatedAt;

  ShoppingItem({
    required this.id,
    required this.listId,
    required this.name,
    this.quantity = 1,
    this.unit,
    this.estimatedPrice,
    this.actualPrice,
    this.isCompleted = false,
    this.notes,
    this.priority = Priority.medium,
    this.categoryId,
    this.barcode,
    this.imageUrl,
    this.addedBy,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'list_id': listId,
      'name': name,
      'quantity': quantity,
      'unit': unit,
      'estimated_price': estimatedPrice,
      'actual_price': actualPrice,
      'is_completed': isCompleted ? 1 : 0,
      'notes': notes,
      'priority': priority.name,
      'category_id': categoryId,
      'barcode': barcode,
      'image_url': imageUrl,
      'added_by': addedBy,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory ShoppingItem.fromMap(Map<String, dynamic> map) {
    return ShoppingItem(
      id: map['id'] as String,
      listId: map['list_id'] as String,
      name: map['name'] as String,
      quantity: map['quantity'] as int? ?? 1,
      unit: map['unit'] as String?,
      estimatedPrice: map['estimated_price'] != null
          ? (map['estimated_price'] as num).toDouble()
          : null,
      actualPrice: map['actual_price'] != null
          ? (map['actual_price'] as num).toDouble()
          : null,
      isCompleted: (map['is_completed'] as int?) == 1,
      notes: map['notes'] as String?,
      priority: Priority.values.firstWhere(
        (e) => e.name == map['priority'],
        orElse: () => Priority.medium,
      ),
      categoryId: map['category_id'] as String?,
      barcode: map['barcode'] as String?,
      imageUrl: map['image_url'] as String?,
      addedBy: map['added_by'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }

  ShoppingItem copyWith({
    String? id,
    String? listId,
    String? name,
    int? quantity,
    String? unit,
    double? estimatedPrice,
    double? actualPrice,
    bool? isCompleted,
    String? notes,
    Priority? priority,
    String? categoryId,
    String? barcode,
    String? imageUrl,
    String? addedBy,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ShoppingItem(
      id: id ?? this.id,
      listId: listId ?? this.listId,
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      estimatedPrice: estimatedPrice ?? this.estimatedPrice,
      actualPrice: actualPrice ?? this.actualPrice,
      isCompleted: isCompleted ?? this.isCompleted,
      notes: notes ?? this.notes,
      priority: priority ?? this.priority,
      categoryId: categoryId ?? this.categoryId,
      barcode: barcode ?? this.barcode,
      imageUrl: imageUrl ?? this.imageUrl,
      addedBy: addedBy ?? this.addedBy,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  double get subtotal => (actualPrice ?? estimatedPrice ?? 0) * quantity;
}
