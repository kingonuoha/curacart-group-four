import '../utils/validators.dart';

class Medicine {
  const Medicine({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.category,
    required this.form,
    required this.packSize,
    required this.manufacturer,
    required this.price,
    required this.stockStatus,
    required this.description,
    required this.dosage,
    this.isPopular = false,
    this.icon = 'medication',
    this.imageUrl,
  });

  final String id;
  final String name;
  final String categoryId;
  final String category;
  final String form;
  final String packSize;
  final String manufacturer;
  final int price;
  final String stockStatus;
  final String description;
  final String dosage;
  final bool isPopular;
  final String icon;
  final String? imageUrl;

  factory Medicine.fromJson(Map<String, dynamic> json) => Medicine(
    id: json['id'] as String,
    name: json['name'] as String,
    categoryId: json['categoryId'] as String,
    category: json['category'] as String,
    form: json['form'] as String,
    packSize: json['packSize'] as String,
    manufacturer: json['manufacturer'] as String,
    price: json['price'] as int,
    stockStatus: json['stockStatus'] as String,
    description: json['description'] as String,
    dosage: json['dosage'] as String,
    isPopular: json['isPopular'] as bool? ?? false,
    icon: json['icon'] as String? ?? 'medication',
    imageUrl: json['imageUrl'] as String?,
  );

  /// Converts a medicine to JSON so seeded and saved data use the same shape.
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'categoryId': categoryId,
    'category': category,
    'form': form,
    'packSize': packSize,
    'manufacturer': manufacturer,
    'price': price,
    'stockStatus': stockStatus,
    'description': description,
    'dosage': dosage,
    'isPopular': isPopular,
    'icon': icon,
    if (imageUrl != null) 'imageUrl': imageUrl,
  };
}

class Category {
  const Category({required this.id, required this.name, required this.icon});

  final String id;
  final String name;
  final String icon;

  factory Category.fromJson(Map<String, dynamic> json) => Category(
    id: json['id'] as String,
    name: json['name'] as String,
    icon: json['icon'] as String,
  );

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'icon': icon};
}

class CartItem {
  const CartItem({required this.medicineId, required this.quantity});

  final String medicineId;
  final int quantity;

  CartItem copyWith({int? quantity}) =>
      CartItem(medicineId: medicineId, quantity: quantity ?? this.quantity);

  factory CartItem.fromJson(Map<String, dynamic> json) => CartItem(
    medicineId: json['medicineId'] as String,
    quantity: json['quantity'] as int,
  );

  Map<String, dynamic> toJson() => {
    'medicineId': medicineId,
    'quantity': quantity,
  };
}

class OrderItem {
  const OrderItem({
    required this.medicineId,
    required this.quantity,
    required this.unitPrice,
  });

  final String medicineId;
  final int quantity;
  final int unitPrice;

  factory OrderItem.fromJson(Map<String, dynamic> json) => OrderItem(
    medicineId: json['medicineId'] as String,
    quantity: json['quantity'] as int,
    unitPrice: json['unitPrice'] as int,
  );

  Map<String, dynamic> toJson() => {
    'medicineId': medicineId,
    'quantity': quantity,
    'unitPrice': unitPrice,
  };
}

class LocalOrder {
  const LocalOrder({
    required this.id,
    required this.createdAt,
    required this.status,
    required this.items,
    required this.subtotal,
    required this.deliveryFee,
    required this.tax,
    required this.total,
  });

  final String id;
  final DateTime createdAt;
  final String status;
  final List<OrderItem> items;
  final int subtotal;
  final int deliveryFee;
  final int tax;
  final int total;

  factory LocalOrder.fromJson(Map<String, dynamic> json) => LocalOrder(
    id: json['id'] as String,
    createdAt: DateTime.parse(json['createdAt'] as String),
    status: json['status'] as String,
    items: (json['items'] as List<dynamic>)
        .map((item) => OrderItem.fromJson(item as Map<String, dynamic>))
        .toList(),
    subtotal: json['subtotal'] as int,
    deliveryFee: json['deliveryFee'] as int,
    tax: json['tax'] as int,
    total: json['total'] as int,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'createdAt': createdAt.toIso8601String(),
    'status': status,
    'items': items.map((item) => item.toJson()).toList(),
    'subtotal': subtotal,
    'deliveryFee': deliveryFee,
    'tax': tax,
    'total': total,
  };
}

class LocalUser {
  const LocalUser({
    required this.id,
    required this.fullName,
    required this.email,
    required this.password,
    required this.avatarInitials,
    this.rememberMe = false,
  });

  final String id;
  final String fullName;
  final String email;
  final String password;
  final String avatarInitials;
  final bool rememberMe;

  LocalUser copyWith({
    String? fullName,
    String? email,
    String? password,
    bool? rememberMe,
  }) {
    final nextName = fullName ?? this.fullName;
    return LocalUser(
      id: id,
      fullName: nextName,
      email: email ?? this.email,
      password: password ?? this.password,
      avatarInitials: initialsFor(nextName),
      rememberMe: rememberMe ?? this.rememberMe,
    );
  }

  factory LocalUser.fromJson(Map<String, dynamic> json) => LocalUser(
    id: json['id'] as String,
    fullName: json['fullName'] as String,
    email: json['email'] as String,
    password: json['password'] as String,
    avatarInitials: json['avatarInitials'] as String,
    rememberMe: json['rememberMe'] as bool? ?? false,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'fullName': fullName,
    'email': email,
    'password': password,
    'avatarInitials': avatarInitials,
    'rememberMe': rememberMe,
  };
}
