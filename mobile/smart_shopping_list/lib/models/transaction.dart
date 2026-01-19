class Transaction {
  final String id;
  final String userId;
  final String? listId;
  final String? storeId;
  final String? storeName;
  final double totalAmount;
  final DateTime date;
  final String? receiptImage;
  final String? notes;
  final List<PurchasedItem> items;

  Transaction({
    required this.id,
    required this.userId,
    this.listId,
    this.storeId,
    this.storeName,
    required this.totalAmount,
    required this.date,
    this.receiptImage,
    this.notes,
    this.items = const [],
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'list_id': listId,
      'store_id': storeId,
      'store_name': storeName,
      'total_amount': totalAmount,
      'date': date.toIso8601String(),
      'receipt_image': receiptImage,
      'notes': notes,
    };
  }

  factory Transaction.fromMap(Map<String, dynamic> map, {List<PurchasedItem>? items}) {
    return Transaction(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      listId: map['list_id'] as String?,
      storeId: map['store_id'] as String?,
      storeName: map['store_name'] as String?,
      totalAmount: (map['total_amount'] as num).toDouble(),
      date: DateTime.parse(map['date'] as String),
      receiptImage: map['receipt_image'] as String?,
      notes: map['notes'] as String?,
      items: items ?? [],
    );
  }

  Transaction copyWith({
    String? id,
    String? userId,
    String? listId,
    String? storeId,
    String? storeName,
    double? totalAmount,
    DateTime? date,
    String? receiptImage,
    String? notes,
    List<PurchasedItem>? items,
  }) {
    return Transaction(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      listId: listId ?? this.listId,
      storeId: storeId ?? this.storeId,
      storeName: storeName ?? this.storeName,
      totalAmount: totalAmount ?? this.totalAmount,
      date: date ?? this.date,
      receiptImage: receiptImage ?? this.receiptImage,
      notes: notes ?? this.notes,
      items: items ?? this.items,
    );
  }
}

class PurchasedItem {
  final String id;
  final String transactionId;
  final String name;
  final int quantity;
  final double price;
  final String? categoryId;

  PurchasedItem({
    required this.id,
    required this.transactionId,
    required this.name,
    required this.quantity,
    required this.price,
    this.categoryId,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'transaction_id': transactionId,
      'name': name,
      'quantity': quantity,
      'price': price,
      'category_id': categoryId,
    };
  }

  factory PurchasedItem.fromMap(Map<String, dynamic> map) {
    return PurchasedItem(
      id: map['id'] as String,
      transactionId: map['transaction_id'] as String,
      name: map['name'] as String,
      quantity: map['quantity'] as int,
      price: (map['price'] as num).toDouble(),
      categoryId: map['category_id'] as String?,
    );
  }

  double get subtotal => price * quantity;
}
