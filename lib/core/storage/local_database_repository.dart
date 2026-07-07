import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_models.dart';
import 'local_database.dart';

const int _currentSchemaVersion = 2;
const String _storageKey = 'cura_cart_local_database';

/// SharedPreferences-backed implementation of [LocalDatabase].
///
/// The entire data document is stored as a single JSON string under
/// [_storageKey]. On first launch the store is seeded from the bundled
/// [assets/data/default_database.json].
class SharedPreferencesDatabase implements LocalDatabase {
  SharedPreferencesDatabase({SharedPreferences? preferences}) {
    _preferences = preferences;
  }

  SharedPreferences? _preferences;
  Map<String, dynamic>? _data;

  @override
  Future<void> load() async {
    _preferences ??= await SharedPreferences.getInstance();
    final saved = _preferences!.getString(_storageKey);

    if (saved != null) {
      _data = jsonDecode(saved) as Map<String, dynamic>;
      final version = _data!['schemaVersion'] as int? ?? 0;
      if (version != _currentSchemaVersion) {
        _data = null;
        await _preferences!.remove(_storageKey);
      }
    }

    if (_data == null) {
      final raw =
          await rootBundle.loadString('assets/data/default_database.json');
      _data = jsonDecode(raw) as Map<String, dynamic>;
    }
  }

  @override
  Future<void> persist(Map<String, dynamic> data) async {
    _data = data;
    await _preferences?.setString(_storageKey, jsonEncode(data));
  }

  @override
  Future<Map<String, dynamic>?> fetchData() async => _data;

  @override
  List<Medicine> getMedicines() {
    final list = (_data!['medicines'] as List<dynamic>);
    return list
        .map((item) => Medicine.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  @override
  List<Category> getCategories() {
    final list = (_data!['categories'] as List<dynamic>);
    return list
        .map((item) => Category.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  @override
  List<CartItem> getCart() {
    final items =
        (_data!['cart'] as Map<String, dynamic>)['items'] as List<dynamic>;
    return items
        .map((item) => CartItem.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  @override
  List<LocalOrder> getOrders() {
    final list = (_data!['orders'] as List<dynamic>);
    return list
        .map((item) => LocalOrder.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  @override
  List<LocalUser> getUsers() {
    final list = (_data!['users'] as List<dynamic>);
    return list
        .map((item) => LocalUser.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  @override
  Map<String, dynamic> getSession() {
    return _data!['session'] as Map<String, dynamic>;
  }

  @override
  Map<String, dynamic> getSettings() {
    return _data!['settings'] as Map<String, dynamic>;
  }
}
