import 'package:cura_cart/core/models/app_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // ---------------------------------------------------------------------------
  // Medicine serialization tests
  // ---------------------------------------------------------------------------
  group('Medicine fromJson / toJson round-trip', () {
    test('round-trips all fields including defaults', () {
      const json = {
        'id': 'med_test',
        'name': 'Test Medicine',
        'categoryId': 'pain_relief',
        'category': 'Pain Relief',
        'form': 'Tablet',
        'packSize': '10 Tablets',
        'manufacturer': 'Cura Labs',
        'price': 2500,
        'stockStatus': 'In Stock',
        'description': 'A demo medicine.',
        'dosage': 'Use as directed.',
        'isPopular': true,
        'icon': 'pill',
      };
      final medicine = Medicine.fromJson(json);
      expect(medicine.id, 'med_test');
      expect(medicine.isPopular, true);
      expect(medicine.icon, 'pill');
      expect(medicine.price, 2500);

      final output = medicine.toJson();
      expect(output['id'], 'med_test');
      expect(output['isPopular'], true);
      expect(output['icon'], 'pill');
      expect(output['price'], 2500);
      expect(output, json);
    });

    test('applies defaults for missing isPopular and icon', () {
      final medicine = Medicine.fromJson({
        'id': 'med_no_defaults',
        'name': 'No Defaults',
        'categoryId': 'vitamins',
        'category': 'Vitamins',
        'form': 'Capsule',
        'packSize': '30 Capsules',
        'manufacturer': 'Wellness Labs',
        'price': 5000,
        'stockStatus': 'In Stock',
        'description': 'Medicine without optional fields.',
        'dosage': 'Take one daily.',
        // isPopular and icon intentionally omitted
      });
      expect(medicine.isPopular, false);
      expect(medicine.icon, 'medication');

      final output = medicine.toJson();
      expect(output['isPopular'], false);
      expect(output['icon'], 'medication');
    });

    test('handles isPopular false explicitly', () {
      final medicine = Medicine.fromJson({
        'id': 'med_pop',
        'name': 'Not Popular',
        'categoryId': 'skincare',
        'category': 'Skincare',
        'form': 'Cream',
        'packSize': '15g',
        'manufacturer': 'DermaCare',
        'price': 6500,
        'stockStatus': 'In Stock',
        'description': 'Not popular.',
        'dosage': 'As directed.',
        'isPopular': false,
        'icon': 'clean_hands',
      });
      expect(medicine.isPopular, false);
    });
  });

  // ---------------------------------------------------------------------------
  // Category serialization tests
  // ---------------------------------------------------------------------------
  group('Category fromJson / toJson round-trip', () {
    test('round-trips all fields', () {
      const json = {
        'id': 'pain_relief',
        'name': 'Painkillers',
        'icon': 'pill',
      };
      final category = Category.fromJson(json);
      expect(category.id, 'pain_relief');
      expect(category.name, 'Painkillers');
      expect(category.icon, 'pill');

      expect(category.toJson(), json);
    });
  });

  // ---------------------------------------------------------------------------
  // CartItem serialization tests
  // ---------------------------------------------------------------------------
  group('CartItem fromJson / toJson round-trip', () {
    test('round-trips all fields', () {
      const json = {
        'medicineId': 'med_paracetamol_500',
        'quantity': 2,
      };
      final item = CartItem.fromJson(json);
      expect(item.medicineId, 'med_paracetamol_500');
      expect(item.quantity, 2);

      expect(item.toJson(), json);
    });

    test('copyWith updates quantity', () {
      final item = CartItem(medicineId: 'med_test', quantity: 1);
      final updated = item.copyWith(quantity: 5);
      expect(updated.medicineId, 'med_test');
      expect(updated.quantity, 5);
    });

    test('copyWith with null quantity returns same fields', () {
      final item = CartItem(medicineId: 'med_test', quantity: 3);
      final copied = item.copyWith();
      expect(copied.medicineId, item.medicineId);
      expect(copied.quantity, item.quantity);
    });
  });

  // ---------------------------------------------------------------------------
  // OrderItem serialization tests
  // ---------------------------------------------------------------------------
  group('OrderItem fromJson / toJson round-trip', () {
    test('round-trips all fields', () {
      const json = {
        'medicineId': 'med_vitamin_c_1000',
        'quantity': 1,
        'unitPrice': 12000,
      };
      final item = OrderItem.fromJson(json);
      expect(item.medicineId, 'med_vitamin_c_1000');
      expect(item.quantity, 1);
      expect(item.unitPrice, 12000);

      expect(item.toJson(), json);
    });
  });

  // ---------------------------------------------------------------------------
  // LocalOrder serialization tests
  // ---------------------------------------------------------------------------
  group('LocalOrder fromJson / toJson round-trip', () {
    test('round-trips with items', () {
      final json = {
        'id': 'CC-00123',
        'createdAt': '2026-06-12T10:00:00.000Z',
        'status': 'delivered',
        'items': [
          {
            'medicineId': 'med_paracetamol_500',
            'quantity': 1,
            'unitPrice': 2500,
          },
        ],
        'subtotal': 2500,
        'deliveryFee': 0,
        'tax': 0,
        'total': 2500,
      };
      final order = LocalOrder.fromJson(json);
      expect(order.id, 'CC-00123');
      expect(order.createdAt, DateTime.utc(2026, 6, 12, 10, 0, 0));
      expect(order.status, 'delivered');
      expect(order.items.length, 1);
      expect(order.items[0].medicineId, 'med_paracetamol_500');
      expect(order.subtotal, 2500);
      expect(order.total, 2500);

      final output = order.toJson();
      expect(output['id'], 'CC-00123');
      expect(output['items'].length, 1);
      expect(output['items'][0]['medicineId'], 'med_paracetamol_500');
      expect(output['subtotal'], 2500);
    });

    test('handles empty items list', () {
      final json = {
        'id': 'CC-00124',
        'createdAt': '2026-06-14T10:00:00.000Z',
        'status': 'processing',
        'items': <dynamic>[],
        'subtotal': 0,
        'deliveryFee': 0,
        'tax': 0,
        'total': 0,
      };
      final order = LocalOrder.fromJson(json);
      expect(order.items, isEmpty);
      expect(order.toJson()['items'], isEmpty);
    });
  });

  // ---------------------------------------------------------------------------
  // LocalUser serialization tests
  // ---------------------------------------------------------------------------
  group('LocalUser fromJson / toJson round-trip', () {
    test('round-trips all fields with rememberMe true', () {
      const json = {
        'id': 'user_001',
        'fullName': 'Alex Oladele',
        'email': 'alex.oladele@example.com',
        'password': 'password',
        'avatarInitials': 'AO',
        'rememberMe': true,
      };
      final user = LocalUser.fromJson(json);
      expect(user.id, 'user_001');
      expect(user.fullName, 'Alex Oladele');
      expect(user.rememberMe, true);

      expect(user.toJson(), json);
    });

    test('applies default for missing rememberMe', () {
      final user = LocalUser.fromJson({
        'id': 'user_002',
        'fullName': 'Jane Doe',
        'email': 'jane@example.com',
        'password': 'secret',
        'avatarInitials': 'JD',
        // rememberMe intentionally omitted
      });
      expect(user.rememberMe, false);

      final output = user.toJson();
      expect(output['rememberMe'], false);
    });

    test('copyWith updates name and regenerates initials', () {
      final user = LocalUser(
        id: 'user_003',
        fullName: 'John Smith',
        email: 'john@example.com',
        password: 'pass',
        avatarInitials: 'JS',
        rememberMe: false,
      );
      final updated = user.copyWith(fullName: 'John Doe');
      expect(updated.fullName, 'John Doe');
      expect(updated.avatarInitials, 'JD');
      expect(updated.email, 'john@example.com');
    });

    test('copyWith with no args returns same fields', () {
      final user = LocalUser(
        id: 'user_004',
        fullName: 'Test User',
        email: 'test@example.com',
        password: 'pwd',
        avatarInitials: 'TU',
        rememberMe: true,
      );
      final copied = user.copyWith();
      expect(copied.id, user.id);
      expect(copied.fullName, user.fullName);
      expect(copied.email, user.email);
      expect(copied.password, user.password);
      expect(copied.avatarInitials, user.avatarInitials);
      expect(copied.rememberMe, user.rememberMe);
    });
  });
}
