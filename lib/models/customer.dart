class Customer {
  final String id;
  final String name;
  final String? email;
  final String? phone;
  final String? address;
  final int loyaltyPoints;
  final double totalSpent;
  final DateTime createdAt;
  final DateTime lastVisit;
  final bool isActive;

  Customer({
    required this.id,
    required this.name,
    this.email,
    this.phone,
    this.address,
    this.loyaltyPoints = 0,
    this.totalSpent = 0,
    required this.createdAt,
    required this.lastVisit,
    this.isActive = true,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'address': address,
      'loyaltyPoints': loyaltyPoints,
      'totalSpent': totalSpent,
      'createdAt': createdAt.toIso8601String(),
      'lastVisit': lastVisit.toIso8601String(),
      'isActive': isActive ? 1 : 0,
    };
  }

  factory Customer.fromMap(Map<String, dynamic> map) {
    return Customer(
      id: map['id'],
      name: map['name'],
      email: map['email'],
      phone: map['phone'],
      address: map['address'],
      loyaltyPoints: map['loyaltyPoints'] ?? 0,
      totalSpent: map['totalSpent'] ?? 0,
      createdAt: DateTime.parse(map['createdAt']),
      lastVisit: DateTime.parse(map['lastVisit']),
      isActive: map['isActive'] == 1,
    );
  }

  Customer copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? address,
    int? loyaltyPoints,
    double? totalSpent,
    DateTime? createdAt,
    DateTime? lastVisit,
    bool? isActive,
  }) {
    return Customer(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      loyaltyPoints: loyaltyPoints ?? this.loyaltyPoints,
      totalSpent: totalSpent ?? this.totalSpent,
      createdAt: createdAt ?? this.createdAt,
      lastVisit: lastVisit ?? this.lastVisit,
      isActive: isActive ?? this.isActive,
    );
  }
}