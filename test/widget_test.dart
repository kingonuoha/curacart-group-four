import 'package:cura_cart/core/models/app_models.dart';
import 'package:cura_cart/core/utils/currency_formatter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('medicine model serializes from and to json', () {
    final medicine = Medicine.fromJson(const {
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
    });

    expect(medicine.name, 'Test Medicine');
    expect(medicine.toJson()['price'], 2500);
    expect(medicine.toJson()['isPopular'], true);
  });

  test('naira formatter adds currency and separators', () {
    expect(formatNaira(2500), '₦2,500');
    expect(formatNaira(12000), '₦12,000');
  });
}
