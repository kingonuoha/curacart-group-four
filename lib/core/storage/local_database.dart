import '../models/app_models.dart';

/// Abstract interface for the local data persistence layer.
///
/// Implementations can store data in SharedPreferences, SQLite, files, etc.
/// This abstraction makes the app backend-ready -- a future RemoteDatabase
/// class can implement the same contract.
abstract class LocalDatabase {
  /// Loads data from the persistent store into memory.
  Future<void> load();

  /// Persists the full data document to the store.
  Future<void> persist(Map<String, dynamic> data);

  /// Returns the full cached data map, or null if not yet loaded.
  Future<Map<String, dynamic>?> fetchData();

  // ---------------------------------------------------------------------------
  // Typed getters -- each parses a section of the cached data map.
  // ---------------------------------------------------------------------------

  /// All medicine records.
  List<Medicine> getMedicines();

  /// All product categories.
  List<Category> getCategories();

  /// Items currently in the cart.
  List<CartItem> getCart();

  /// Past customer orders.
  List<LocalOrder> getOrders();

  /// Registered local user accounts.
  List<LocalUser> getUsers();

  /// Session data (onboarding status, current user id, etc.).
  Map<String, dynamic> getSession();

  /// App settings (dark mode preference, etc.).
  Map<String, dynamic> getSettings();
}
