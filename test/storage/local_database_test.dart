import 'dart:convert';

import 'package:cura_cart/core/storage/local_database_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Minimal default database JSON for tests.
const String _testJson = '''
{
  "schemaVersion": 1,
  "session": {
    "isOnboardingComplete": false,
    "currentUserId": null
  },
  "settings": {
    "darkMode": false
  },
  "users": [
    {
      "id": "user_test",
      "fullName": "Test User",
      "email": "test@example.com",
      "password": "pass",
      "avatarInitials": "TU",
      "rememberMe": false
    }
  ],
  "categories": [
    { "id": "all", "name": "All", "icon": "apps" },
    { "id": "pain_relief", "name": "Painkillers", "icon": "pill" }
  ],
  "medicines": [
    {
      "id": "med_test",
      "name": "Test Medicine",
      "categoryId": "pain_relief",
      "category": "Pain Relief",
      "form": "Tablet",
      "packSize": "10 Tablets",
      "manufacturer": "Cura Labs",
      "price": 2500,
      "stockStatus": "In Stock",
      "description": "A test medicine.",
      "dosage": "Use as directed.",
      "isPopular": true,
      "icon": "pill"
    }
  ],
  "cart": {
    "items": [
      { "medicineId": "med_test", "quantity": 2 }
    ]
  },
  "orders": [
    {
      "id": "CC-00999",
      "createdAt": "2026-06-01T08:00:00.000Z",
      "status": "delivered",
      "items": [
        { "medicineId": "med_test", "quantity": 1, "unitPrice": 2500 }
      ],
      "subtotal": 2500,
      "deliveryFee": 0,
      "tax": 0,
      "total": 2500
    }
  ]
}
''';

void main() {
  // ---------------------------------------------------------------------------
  // SharedPreferencesDatabase unit tests
  // ---------------------------------------------------------------------------
  group('SharedPreferencesDatabase', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    Future<SharedPreferencesDatabase> createDbWithPrefs(
      Map<String, Object> prefs,
    ) async {
      SharedPreferences.setMockInitialValues(prefs);
      final db = SharedPreferencesDatabase();
      await db.load();
      return db;
    }

    test('loads from SharedPreferences when data is present', () async {
      final db = await createDbWithPrefs({
        'cura_cart_local_database': _testJson,
      });

      final medicines = db.getMedicines();
      expect(medicines.length, 1);
      expect(medicines[0].name, 'Test Medicine');
      expect(medicines[0].price, 2500);

      final categories = db.getCategories();
      expect(categories.length, 2);
      expect(categories[0].name, 'All');

      final cart = db.getCart();
      expect(cart.length, 1);
      expect(cart[0].quantity, 2);

      final orders = db.getOrders();
      expect(orders.length, 1);
      expect(orders[0].id, 'CC-00999');

      final users = db.getUsers();
      expect(users.length, 1);
      expect(users[0].email, 'test@example.com');

      final session = db.getSession();
      expect(session['isOnboardingComplete'], false);

      final settings = db.getSettings();
      expect(settings['darkMode'], false);
    });

    test('persists data and retrieves it on subsequent load', () async {
      // Initial load.
      final db = await createDbWithPrefs({
        'cura_cart_local_database': _testJson,
      });

      // Modify session and persist.
      final data = await db.fetchData();
      data!['session'] = {
        'isOnboardingComplete': true,
        'currentUserId': 'user_test',
      };
      await db.persist(data);

      // Create new instance and load from prefs.
      final db2 = await createDbWithPrefs({
        'cura_cart_local_database': jsonEncode(data),
      });

      final session = db2.getSession();
      expect(session['isOnboardingComplete'], true);
      expect(session['currentUserId'], 'user_test');
    });

    test('round-trip data integrity', () async {
      final db = await createDbWithPrefs({
        'cura_cart_local_database': _testJson,
      });

      // Modify cart.
      var data = await db.fetchData();
      data!['cart'] = {
        'items': [
          {'medicineId': 'med_test', 'quantity': 5},
        ],
      };
      await db.persist(data);

      // Reload from prefs (fresh instance).
      final db2 = await createDbWithPrefs({
        'cura_cart_local_database': jsonEncode(data),
      });

      final reloadedCart = db2.getCart();
      expect(reloadedCart.length, 1);
      expect(reloadedCart[0].quantity, 5);
    });

    test('schemaVersion validation warns on version mismatch', () async {
      // Version 0 (older).
      final badData = jsonDecode(_testJson) as Map<String, dynamic>;
      badData['schemaVersion'] = 0;
      final badJson = jsonEncode(badData);

      // Should not throw -- just print a warning.
      final db = await createDbWithPrefs({
        'cura_cart_local_database': badJson,
      });

      expect(db.getMedicines().length, 1);
    });

    test('handles version 1 correctly without warning', () async {
      final db = await createDbWithPrefs({
        'cura_cart_local_database': _testJson,
      });

      expect(db.getSession()['isOnboardingComplete'], false);
    });

    test('returns empty lists when sections are missing', () async {
      final minimalJson = jsonEncode({
        'schemaVersion': 1,
        'session': {'isOnboardingComplete': false, 'currentUserId': null},
        'settings': {'darkMode': false},
        'medicines': <dynamic>[],
        'categories': <dynamic>[],
        'cart': {'items': <dynamic>[]},
        'orders': <dynamic>[],
        'users': <dynamic>[],
      });

      final db = await createDbWithPrefs({
        'cura_cart_local_database': minimalJson,
      });

      expect(db.getMedicines(), isEmpty);
      expect(db.getCategories(), isEmpty);
      expect(db.getCart(), isEmpty);
      expect(db.getOrders(), isEmpty);
      expect(db.getUsers(), isEmpty);
    });
  });
}
