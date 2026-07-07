import 'package:flutter/foundation.dart' hide Category;

import '../storage/local_database.dart';
import '../utils/validators.dart';
import 'app_models.dart';

class AppState extends ChangeNotifier {
  AppState({required this._database});

  final LocalDatabase _database;

  bool isReady = false;
  bool isOnboardingComplete = false;
  bool darkMode = false;
  String? currentUserId;
  List<Medicine> medicines = [];
  List<Category> categories = [];
  List<CartItem> cart = [];
  List<LocalOrder> orders = [];
  List<LocalUser> users = [];

  LocalUser? get currentUser {
    for (final user in users) {
      if (user.id == currentUserId) return user;
    }
    return null;
  }

  int get cartCount => cart.fold(0, (sum, item) => sum + item.quantity);

  int get cartSubtotal => cart.fold(
    0,
    (sum, item) => sum + medicineById(item.medicineId).price * item.quantity,
  );

  int get cartTax => (cartSubtotal * 0.075).round();

  int get cartTotal => cartSubtotal + cartTax;

  /// Loads saved local data, or seeds the app from the bundled JSON on first run.
  Future<void> load() async {
    await _database.load();
    final data = await _database.fetchData();
    if (data != null) {
      _hydrate(data);
    }
    isReady = true;
    notifyListeners();
  }

  /// Saves the complete local database document after every user-facing change.
  Future<void> persist() async {
    await _database.persist(toJson());
  }

  Medicine medicineById(String id) => medicines.firstWhere(
    (medicine) => medicine.id == id,
    orElse: () => medicines.first,
  );

  List<Medicine> filteredMedicines(String query, String categoryId) {
    final normalized = query.trim().toLowerCase();
    return medicines.where((medicine) {
      final categoryMatches =
          categoryId == 'all' || medicine.categoryId == categoryId;
      final queryMatches =
          normalized.isEmpty ||
          medicine.name.toLowerCase().contains(normalized) ||
          medicine.category.toLowerCase().contains(normalized) ||
          medicine.manufacturer.toLowerCase().contains(normalized) ||
          medicine.form.toLowerCase().contains(normalized);
      return categoryMatches && queryMatches;
    }).toList();
  }

  /// Marks onboarding as complete so returning users skip the introduction.
  Future<void> completeOnboarding() async {
    isOnboardingComplete = true;
    await persist();
    notifyListeners();
  }

  /// Validates local credentials and starts a demo-only session.
  Future<String?> login(String email, String password, bool rememberMe) async {
    if (!isValidEmail(email)) return 'Enter a valid email address.';
    if (password.isEmpty) return 'Enter your password.';
    for (var i = 0; i < users.length; i++) {
      final user = users[i];
      if (user.email.toLowerCase() == email.trim().toLowerCase() &&
          user.password == password) {
        users[i] = user.copyWith(rememberMe: rememberMe);
        currentUserId = user.id;
        await persist();
        notifyListeners();
        return null;
      }
    }
    return 'No local account matched those details.';
  }

  /// Creates a local-only demo account and signs the new user in immediately.
  Future<String?> register(
    String fullName,
    String email,
    String password,
    String confirmPassword,
  ) async {
    if (fullName.trim().isEmpty) return 'Enter your full name.';
    if (!isValidEmail(email)) return 'Enter a valid email address.';
    if (password.length < 4) {
      return 'Use at least 4 characters for the demo password.';
    }
    if (password != confirmPassword) return 'Passwords do not match.';
    final exists = users.any(
      (user) => user.email.toLowerCase() == email.trim().toLowerCase(),
    );
    if (exists) return 'That email is already registered locally.';
    final id = 'user_${DateTime.now().millisecondsSinceEpoch}';
    final user = LocalUser(
      id: id,
      fullName: fullName.trim(),
      email: email.trim(),
      password: password,
      avatarInitials: initialsFor(fullName),
      rememberMe: true,
    );
    users = [...users, user];
    currentUserId = id;
    await persist();
    notifyListeners();
    return null;
  }

  /// Adds medicine to the cart and merges quantities when it already exists.
  Future<void> addToCart(String medicineId, {int quantity = 1}) async {
    final index = cart.indexWhere((item) => item.medicineId == medicineId);
    if (index == -1) {
      cart = [
        ...cart,
        CartItem(medicineId: medicineId, quantity: quantity.clamp(1, 10)),
      ];
    } else {
      final item = cart[index];
      cart[index] = item.copyWith(
        quantity: (item.quantity + quantity).clamp(1, 10),
      );
    }
    await persist();
    notifyListeners();
  }

  /// Updates one cart row while keeping quantities inside the allowed range.
  Future<void> updateQuantity(String medicineId, int quantity) async {
    if (quantity < 1) return;
    cart = cart
        .map(
          (item) => item.medicineId == medicineId
              ? item.copyWith(quantity: quantity.clamp(1, 10))
              : item,
        )
        .toList();
    await persist();
    notifyListeners();
  }

  /// Removes a single product from the cart.
  Future<void> removeFromCart(String medicineId) async {
    cart = cart.where((item) => item.medicineId != medicineId).toList();
    await persist();
    notifyListeners();
  }

  /// Clears every cart item after the user confirms the action.
  Future<void> clearCart() async {
    cart = [];
    await persist();
    notifyListeners();
  }

  /// Creates a local order from the cart and then empties the cart.
  Future<LocalOrder?> checkout() async {
    if (cart.isEmpty) return null;
    final order = LocalOrder(
      id: 'CC-${(orders.length + 126).toString().padLeft(5, '0')}',
      createdAt: DateTime.now(),
      status: 'processing',
      items: cart
          .map(
            (item) => OrderItem(
              medicineId: item.medicineId,
              quantity: item.quantity,
              unitPrice: medicineById(item.medicineId).price,
            ),
          )
          .toList(),
      subtotal: cartSubtotal,
      deliveryFee: 0,
      tax: cartTax,
      total: cartTotal,
    );
    orders = [order, ...orders];
    cart = [];
    await persist();
    notifyListeners();
    return order;
  }

  /// Persists dark mode so the setting survives app restarts.
  Future<void> setDarkMode(bool value) async {
    darkMode = value;
    await persist();
    notifyListeners();
  }

  /// Updates the signed-in user's local profile details.
  Future<void> updateProfile(String fullName, String email) async {
    final id = currentUserId;
    if (id == null) return;
    users = users
        .map(
          (user) => user.id == id
              ? user.copyWith(fullName: fullName, email: email)
              : user,
        )
        .toList();
    await persist();
    notifyListeners();
  }

  /// Clears the active session without deleting any local app data.
  Future<void> logout() async {
    currentUserId = null;
    await persist();
    notifyListeners();
  }

  void _hydrate(Map<String, dynamic> json) {
    isOnboardingComplete =
        (json['session'] as Map<String, dynamic>)['isOnboardingComplete']
            as bool? ??
        false;
    currentUserId =
        (json['session'] as Map<String, dynamic>)['currentUserId'] as String?;
    darkMode =
        (json['settings'] as Map<String, dynamic>)['darkMode'] as bool? ??
        false;
    medicines = (json['medicines'] as List<dynamic>)
        .map((item) => Medicine.fromJson(item as Map<String, dynamic>))
        .toList();
    categories = (json['categories'] as List<dynamic>)
        .map((item) => Category.fromJson(item as Map<String, dynamic>))
        .toList();
    cart = ((json['cart'] as Map<String, dynamic>)['items'] as List<dynamic>)
        .map((item) => CartItem.fromJson(item as Map<String, dynamic>))
        .toList();
    orders = (json['orders'] as List<dynamic>)
        .map((item) => LocalOrder.fromJson(item as Map<String, dynamic>))
        .toList();
    users = (json['users'] as List<dynamic>)
        .map((item) => LocalUser.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Map<String, dynamic> toJson() => {
    'schemaVersion': 1,
    'session': {
      'isOnboardingComplete': isOnboardingComplete,
      'currentUserId': currentUserId,
    },
    'settings': {'darkMode': darkMode},
    'medicines': medicines.map((item) => item.toJson()).toList(),
    'categories': categories.map((item) => item.toJson()).toList(),
    'cart': {'items': cart.map((item) => item.toJson()).toList()},
    'orders': orders.map((item) => item.toJson()).toList(),
    'users': users.map((item) => item.toJson()).toList(),
  };
}
