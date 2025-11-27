class ProductCategory {
  final String id;
  final String name;
  final String? description;

  ProductCategory({
    required this.id,
    required this.name,
    this.description,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
    };
  }

  factory ProductCategory.fromMap(Map<String, dynamic> map) {
    return ProductCategory(
      id: map['id'],
      name: map['name'],
      description: map['description'],
    );
  }
}

class Product {
  final String id;
  final String name;
  final String? description;
  final String barcode;
  final String categoryId;
  final double sellingPrice;
  final double costPrice;
  final int stock;
  final int minStock;
  final String? imageUrl;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isActive;

  Product({
    required this.id,
    required this.name,
    this.description,
    required this.barcode,
    required this.categoryId,
    required this.sellingPrice,
    required this.costPrice,
    required this.stock,
    this.minStock = 0,
    this.imageUrl,
    required this.createdAt,
    required this.updatedAt,
    this.isActive = true,
  });

  double get profitMargin => sellingPrice - costPrice;
  double get profitPercentage => costPrice > 0 ? (profitMargin / costPrice) * 100 : 0;
  bool get isLowStock => stock <= minStock;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'barcode': barcode,
      'categoryId': categoryId,
      'sellingPrice': sellingPrice,
      'costPrice': costPrice,
      'stock': stock,
      'minStock': minStock,
      'imageUrl': imageUrl,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'isActive': isActive ? 1 : 0,
    };
  }

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'],
      name: map['name'],
      description: map['description'],
      barcode: map['barcode'],
      categoryId: map['categoryId'],
      sellingPrice: map['sellingPrice'],
      costPrice: map['costPrice'],
      stock: map['stock'],
      minStock: map['minStock'] ?? 0,
      imageUrl: map['imageUrl'],
      createdAt: DateTime.parse(map['createdAt']),
      updatedAt: DateTime.parse(map['updatedAt']),
      isActive: map['isActive'] == 1,
    );
  }

  Product copyWith({
    String? id,
    String? name,
    String? description,
    String? barcode,
    String? categoryId,
    double? sellingPrice,
    double? costPrice,
    int? stock,
    int? minStock,
    String? imageUrl,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isActive,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      barcode: barcode ?? this.barcode,
      categoryId: categoryId ?? this.categoryId,
      sellingPrice: sellingPrice ?? this.sellingPrice,
      costPrice: costPrice ?? this.costPrice,
      stock: stock ?? this.stock,
      minStock: minStock ?? this.minStock,
      imageUrl: imageUrl ?? this.imageUrl,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isActive: isActive ?? this.isActive,
    );
  }
}