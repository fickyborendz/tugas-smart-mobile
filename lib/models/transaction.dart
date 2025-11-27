enum PaymentMethod { cash, qris, transfer }

enum TransactionStatus { pending, completed, cancelled }

class TransactionItem {
  final String productId;
  final String productName;
  final int quantity;
  final double unitPrice;
  final double discount; // per item discount
  final double total;

  TransactionItem({
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.unitPrice,
    this.discount = 0,
    required this.total,
  });

  Map<String, dynamic> toMap() {
    return {
      'productId': productId,
      'productName': productName,
      'quantity': quantity,
      'unitPrice': unitPrice,
      'discount': discount,
      'total': total,
    };
  }

  factory TransactionItem.fromMap(Map<String, dynamic> map) {
    return TransactionItem(
      productId: map['productId'],
      productName: map['productName'],
      quantity: map['quantity'],
      unitPrice: map['unitPrice'],
      discount: map['discount'] ?? 0,
      total: map['total'],
    );
  }
}

class Transaction {
  final String id;
  final String? customerId;
  final List<TransactionItem> items;
  final double subtotal;
  final double discount; // total discount
  final double tax; // PPN
  final double total;
  final PaymentMethod paymentMethod;
  final TransactionStatus status;
  final String? cashierId;
  final DateTime createdAt;
  final DateTime? completedAt;
  final String? notes;
  final bool isSynced;

  Transaction({
    required this.id,
    this.customerId,
    required this.items,
    required this.subtotal,
    this.discount = 0,
    this.tax = 0,
    required this.total,
    required this.paymentMethod,
    this.status = TransactionStatus.pending,
    this.cashierId,
    required this.createdAt,
    this.completedAt,
    this.notes,
    this.isSynced = false,
  });

  int get totalItems => items.fold(0, (sum, item) => sum + item.quantity);

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'customerId': customerId,
      'items': items.map((item) => item.toMap()).toList(),
      'subtotal': subtotal,
      'discount': discount,
      'tax': tax,
      'total': total,
      'paymentMethod': paymentMethod.name,
      'status': status.name,
      'cashierId': cashierId,
      'createdAt': createdAt.toIso8601String(),
      'completedAt': completedAt?.toIso8601String(),
      'notes': notes,
      'isSynced': isSynced ? 1 : 0,
    };
  }

  factory Transaction.fromMap(Map<String, dynamic> map) {
    return Transaction(
      id: map['id'],
      customerId: map['customerId'],
      items: (map['items'] as List<dynamic>?)
          ?.map((item) => TransactionItem.fromMap(item))
          .toList() ?? [],
      subtotal: map['subtotal'],
      discount: map['discount'] ?? 0,
      tax: map['tax'] ?? 0,
      total: map['total'],
      paymentMethod: PaymentMethod.values.firstWhere((e) => e.name == map['paymentMethod']),
      status: TransactionStatus.values.firstWhere((e) => e.name == map['status']),
      cashierId: map['cashierId'],
      createdAt: DateTime.parse(map['createdAt']),
      completedAt: map['completedAt'] != null ? DateTime.parse(map['completedAt']) : null,
      notes: map['notes'],
      isSynced: map['isSynced'] == 1,
    );
  }

  Transaction copyWith({
    String? id,
    String? customerId,
    List<TransactionItem>? items,
    double? subtotal,
    double? discount,
    double? tax,
    double? total,
    PaymentMethod? paymentMethod,
    TransactionStatus? status,
    String? cashierId,
    DateTime? createdAt,
    DateTime? completedAt,
    String? notes,
    bool? isSynced,
  }) {
    return Transaction(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      items: items ?? this.items,
      subtotal: subtotal ?? this.subtotal,
      discount: discount ?? this.discount,
      tax: tax ?? this.tax,
      total: total ?? this.total,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      status: status ?? this.status,
      cashierId: cashierId ?? this.cashierId,
      createdAt: createdAt ?? this.createdAt,
      completedAt: completedAt ?? this.completedAt,
      notes: notes ?? this.notes,
      isSynced: isSynced ?? this.isSynced,
    );
  }
}