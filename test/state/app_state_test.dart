import 'package:cura_cart/core/models/app_models.dart';
import 'package:cura_cart/core/models/app_state.dart';
import 'package:cura_cart/core/storage/local_database.dart';
import 'package:flutter_test/flutter_test.dart';

/// A test-friendly LocalDatabase that keeps data in memory.
class MockLocalDatabase implements LocalDatabase {
  Map<String, dynamic>? _data;
  bool loadCalled = false;
  bool persistCalled = false;
  bool getMedicinesCalled = false;
  bool getCategoriesCalled = false;
  bool getCartCalled = false;
  bool getOrdersCalled = false;
  bool getUsersCalled = false;
  bool getSessionCalled = false;
  bool getSettingsCalled = false;

  @override
  Future<void> load() async {
    loadCalled = true;
    _data = {
      'schemaVersion': 1,
      'session': {
        'isOnboardingComplete': false,
        'currentUserId': null,
      },
      'settings': {'darkMode': false},
      'medicines': [
        {
          'id': 'med_test',
          'name': 'Test Medicine',
          'categoryId': 'pain_relief',
          'category': 'Pain Relief',
          'form': 'Tablet',
          'packSize': '10 Tablets',
          'manufacturer': 'Cura Labs',
          'price': 2500,
          'stockStatus': 'In Stock',
          'description': 'A test medicine.',
          'dosage': 'Use as directed.',
          'isPopular': true,
          'icon': 'pill',
        },
        {
          'id': 'med_expensive',
          'name': 'Expensive Med',
          'categoryId': 'vitamins',
          'category': 'Vitamins',
          'form': 'Capsule',
          'packSize': '30 Capsules',
          'manufacturer': 'Wellness Labs',
          'price': 12000,
          'stockStatus': 'In Stock',
          'description': 'An expensive medicine.',
          'dosage': 'Take one daily.',
          'isPopular': false,
          'icon': 'medication_liquid',
        },
      ],
      'categories': [
        {'id': 'all', 'name': 'All', 'icon': 'apps'},
        {'id': 'pain_relief', 'name': 'Painkillers', 'icon': 'pill'},
        {'id': 'vitamins', 'name': 'Vitamins', 'icon': 'pill'},
      ],
      'cart': {'items': <dynamic>[]},
      'orders': <dynamic>[],
      'users': [
        {
          'id': 'user_existing',
          'fullName': 'Existing User',
          'email': 'existing@example.com',
          'password': 'password',
          'avatarInitials': 'EU',
          'rememberMe': false,
        },
      ],
    };
  }

  @override
  Future<void> persist(Map<String, dynamic> data) async {
    persistCalled = true;
    _data = data;
  }

  @override
  Future<Map<String, dynamic>?> fetchData() async => _data;

  @override
  List<Medicine> getMedicines() {
    getMedicinesCalled = true;
    return (_data!['medicines'] as List<dynamic>)
        .map((j) => Medicine.fromJson(j as Map<String, dynamic>))
        .toList();
  }

  @override
  List<Category> getCategories() {
    getCategoriesCalled = true;
    return (_data!['categories'] as List<dynamic>)
        .map((j) => Category.fromJson(j as Map<String, dynamic>))
        .toList();
  }

  @override
  List<CartItem> getCart() {
    getCartCalled = true;
    final items =
        (_data!['cart'] as Map<String, dynamic>)['items'] as List<dynamic>;
    return items
        .map((j) => CartItem.fromJson(j as Map<String, dynamic>))
        .toList();
  }

  @override
  List<LocalOrder> getOrders() {
    getOrdersCalled = true;
    return (_data!['orders'] as List<dynamic>)
        .map((j) => LocalOrder.fromJson(j as Map<String, dynamic>))
        .toList();
  }

  @override
  List<LocalUser> getUsers() {
    getUsersCalled = true;
    return (_data!['users'] as List<dynamic>)
        .map((j) => LocalUser.fromJson(j as Map<String, dynamic>))
        .toList();
  }

  @override
  Map<String, dynamic> getSession() {
    getSessionCalled = true;
    return _data!['session'] as Map<String, dynamic>;
  }

  @override
  Map<String, dynamic> getSettings() {
    getSettingsCalled = true;
    return _data!['settings'] as Map<String, dynamic>;
  }
}

void main() {
  // ---------------------------------------------------------------------------
  // AppState unit tests
  // ---------------------------------------------------------------------------
  group('AppState', () {
    late AppState state;
    late MockLocalDatabase db;
    int notifyCount = 0;

    setUp(() async {
      db = MockLocalDatabase();
      state = AppState(database: db);
      notifyCount = 0;
      state.addListener(() => notifyCount++);
      await state.load();
    });

    // -------------------------------------------------------------------------
    // Login tests
    // -------------------------------------------------------------------------
    group('login()', () {
      test('logs in with valid credentials', () async {
        final error = await state.login(
          'existing@example.com',
          'password',
          false,
        );
        expect(error, isNull);
        expect(state.currentUserId, 'user_existing');
        expect(db.persistCalled, true);
        expect(notifyCount, 2); // one from load, one from login
      });

      test('returns error for invalid email format', () async {
        final error = await state.login('not-an-email', 'password', false);
        expect(error, isNotNull);
        expect(state.currentUserId, isNull);
      });

      test('returns error for empty password', () async {
        final error = await state.login(
          'existing@example.com',
          '',
          false,
        );
        expect(error, isNotNull);
      });

      test('returns error for non-existent user', () async {
        final error = await state.login(
          'unknown@example.com',
          'password',
          false,
        );
        expect(error, isNotNull);
        expect(state.currentUserId, isNull);
      });

      test('returns error for wrong password', () async {
        final error = await state.login(
          'existing@example.com',
          'wrongpassword',
          false,
        );
        expect(error, isNotNull);
        expect(state.currentUserId, isNull);
      });
    });

    // -------------------------------------------------------------------------
    // Register tests
    // -------------------------------------------------------------------------
    group('register()', () {
      test('creates a new user and signs in', () async {
        final error = await state.register(
          'New User',
          'new@example.com',
          'password',
          'password',
        );
        expect(error, isNull);
        expect(state.currentUserId, startsWith('user_'));
        expect(state.users.length, 2);
        expect(db.persistCalled, true);
        expect(notifyCount, 2);
      });

      test('returns error for empty name', () async {
        final error = await state.register(
          '  ',
          'new@example.com',
          'password',
          'password',
        );
        expect(error, isNotNull);
      });

      test('returns error for invalid email', () async {
        final error = await state.register(
          'New User',
          'bad-email',
          'password',
          'password',
        );
        expect(error, isNotNull);
      });

      test('returns error for short password', () async {
        final error = await state.register(
          'New User',
          'new@example.com',
          'ab',
          'ab',
        );
        expect(error, isNotNull);
      });

      test('returns error for password mismatch', () async {
        final error = await state.register(
          'New User',
          'new@example.com',
          'password',
          'different',
        );
        expect(error, isNotNull);
      });

      test('returns error for duplicate email', () async {
        await state.register(
          'New User',
          'new@example.com',
          'password',
          'password',
        );
        final error = await state.register(
          'Another User',
          'new@example.com',
          'password',
          'password',
        );
        expect(error, isNotNull);
      });
    });

    // -------------------------------------------------------------------------
    // Cart operation tests
    // -------------------------------------------------------------------------
    group('addToCart()', () {
      test('adds a new item to the cart', () async {
        await state.addToCart('med_test');
        expect(state.cart.length, 1);
        expect(state.cart[0].medicineId, 'med_test');
        expect(state.cart[0].quantity, 1);
        expect(db.persistCalled, true);
      });

      test('merges quantity when item already exists', () async {
        await state.addToCart('med_test', quantity: 2);
        await state.addToCart('med_test', quantity: 3);
        expect(state.cart.length, 1);
        expect(state.cart[0].quantity, 5);
      });

      test('clamps quantity to max 10', () async {
        await state.addToCart('med_test', quantity: 20);
        expect(state.cart[0].quantity, 10);
      });

      test('clamps quantity to min 1', () async {
        await state.addToCart('med_test', quantity: 0);
        expect(state.cart[0].quantity, 1);
      });
    });

    group('updateQuantity()', () {
      test('updates quantity of an existing item', () async {
        await state.addToCart('med_test');
        await state.updateQuantity('med_test', 5);
        expect(state.cart[0].quantity, 5);
        expect(db.persistCalled, true);
      });

      test('ignores calls for quantity below 1', () async {
        await state.addToCart('med_test');
        await state.updateQuantity('med_test', 0);
        expect(state.cart[0].quantity, 1);
      });

      test('clamps to max 10', () async {
        await state.addToCart('med_test');
        await state.updateQuantity('med_test', 15);
        expect(state.cart[0].quantity, 10);
      });
    });

    group('removeFromCart()', () {
      test('removes an item from the cart', () async {
        await state.addToCart('med_test');
        await state.addToCart('med_expensive');
        expect(state.cart.length, 2);

        await state.removeFromCart('med_test');
        expect(state.cart.length, 1);
        expect(state.cart[0].medicineId, 'med_expensive');
        expect(db.persistCalled, true);
      });
    });

    group('clearCart()', () {
      test('empties the cart', () async {
        await state.addToCart('med_test');
        await state.clearCart();
        expect(state.cart, isEmpty);
        expect(db.persistCalled, true);
      });
    });

    group('checkout()', () {
      test('creates an order and empties the cart', () async {
        await state.addToCart('med_test', quantity: 2);
        final order = await state.checkout();
        expect(order, isNotNull);
        expect(order!.id, startsWith('CC-'));
        expect(order.items.length, 1);
        expect(order.items[0].unitPrice, 2500);
        expect(state.cart, isEmpty);
        expect(state.orders.length, 1);
        expect(db.persistCalled, true);
      });

      test('returns null when cart is empty', () async {
        final order = await state.checkout();
        expect(order, isNull);
      });
    });

    // -------------------------------------------------------------------------
    // Dark mode test
    // -------------------------------------------------------------------------
    group('setDarkMode()', () {
      test('sets dark mode and persists', () async {
        expect(state.darkMode, false);
        await state.setDarkMode(true);
        expect(state.darkMode, true);
        expect(db.persistCalled, true);
        expect(notifyCount, 2);
      });
    });

    // -------------------------------------------------------------------------
    // Profile update test
    // -------------------------------------------------------------------------
    group('updateProfile()', () {
      test('updates current user profile', () async {
        await state.login('existing@example.com', 'password', false);
        await state.updateProfile('Updated Name', 'updated@example.com');
        expect(state.currentUser!.fullName, 'Updated Name');
        expect(state.currentUser!.email, 'updated@example.com');
        expect(db.persistCalled, true);
        expect(notifyCount, 3); // load + login + updateProfile
      });

      test('does nothing when no user is signed in', () async {
        await state.updateProfile('Nobody', 'nobody@example.com');
        // No crash, no state change.
      });
    });

    // -------------------------------------------------------------------------
    // Logout test
    // -------------------------------------------------------------------------
    group('logout()', () {
      test('clears current user session', () async {
        await state.login('existing@example.com', 'password', false);
        expect(state.currentUserId, isNotNull);

        await state.logout();
        expect(state.currentUserId, isNull);
        expect(db.persistCalled, true);
        expect(notifyCount, 3); // load + login + logout
      });
    });
  });
}
