class Store {
  final String id;
  final String name;
  final String? description;
  final String? address;
  final String? phone;
  final String? email;
  final String? logoUrl;
  final double taxRate; // PPN rate
  final String currency;
  final DateTime createdAt;
  final bool isActive;

  Store({
    required this.id,
    required this.name,
    this.description,
    this.address,
    this.phone,
    this.email,
    this.logoUrl,
    this.taxRate = 0.11, // 11% PPN
    this.currency = 'IDR',
    required this.createdAt,
    this.isActive = true,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'address': address,
      'phone': phone,
      'email': email,
      'logoUrl': logoUrl,
      'taxRate': taxRate,
      'currency': currency,
      'createdAt': createdAt.toIso8601String(),
      'isActive': isActive ? 1 : 0,
    };
  }

  factory Store.fromMap(Map<String, dynamic> map) {
    return Store(
      id: map['id'],
      name: map['name'],
      description: map['description'],
      address: map['address'],
      phone: map['phone'],
      email: map['email'],
      logoUrl: map['logoUrl'],
      taxRate: map['taxRate'] ?? 0.11,
      currency: map['currency'] ?? 'IDR',
      createdAt: DateTime.parse(map['createdAt']),
      isActive: map['isActive'] == 1,
    );
  }

  Store copyWith({
    String? id,
    String? name,
    String? description,
    String? address,
    String? phone,
    String? email,
    String? logoUrl,
    double? taxRate,
    String? currency,
    DateTime? createdAt,
    bool? isActive,
  }) {
    return Store(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      address: address ?? this.address,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      logoUrl: logoUrl ?? this.logoUrl,
      taxRate: taxRate ?? this.taxRate,
      currency: currency ?? this.currency,
      createdAt: createdAt ?? this.createdAt,
      isActive: isActive ?? this.isActive,
    );
  }
}