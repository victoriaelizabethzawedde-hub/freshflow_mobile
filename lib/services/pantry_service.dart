import 'package:uuid/uuid.dart';

import '../core/constants/app_constants.dart';
import '../models/food_item.dart';
import '../models/freshness.dart';
import 'seed_data.dart';
import 'storage_service.dart';

/// Pantry CRUD + aggregate stats (freshness score, in-stock / low / out counts).
class PantryService {
  PantryService._();
  static final PantryService instance = PantryService._();

  final _uuid = const Uuid();
  final _storage = StorageService.instance;

  List<FoodItem> _items = [];
  List<FoodItem> get items => List.unmodifiable(_items);

  bool _loaded = false;
  bool get isLoaded => _loaded;

  Future<void> load() async {
    if (_loaded) return;
    final json = await _storage.readList(AppConstants.pantryFile);
    if (json.isEmpty) {
      // First launch — seed a representative pantry so the UI is meaningful.
      _items = SeedData.samplePantry(_uuid.v4);
      await _persist();
    } else {
      _items = json.map(FoodItem.fromJson).toList();
    }
    _loaded = true;
  }

  Future<void> _persist() async {
    await _storage.writeList(
      AppConstants.pantryFile,
      _items.map((e) => e.toJson()).toList(),
    );
  }

  // ── CRUD ──────────────────────────────────────────────────────────────────

  Future<FoodItem> addItem(FoodItem item) async {
    final withId = item.id.isEmpty ? item.copyWith(id: _uuid.v4()) : item;
    _items = [..._items, withId];
    await _persist();
    return withId;
  }

  Future<void> updateItem(FoodItem item) async {
    _items = _items.map((e) => e.id == item.id ? item : e).toList();
    await _persist();
  }

  Future<void> deleteItem(String id) async {
    _items = _items.where((e) => e.id != id).toList();
    await _persist();
  }

  Future<void> markUsed(String id) async {
    final item = _items.firstWhere((e) => e.id == id);
    await updateItem(item.copyWith(used: true, quantity: 0));
  }

  Future<void> adjustQuantity(String id, double delta) async {
    final item = _items.firstWhere((e) => e.id == id);
    final next = (item.quantity + delta).clamp(0, 9999);
    await updateItem(item.copyWith(quantity: next.toDouble()));
  }

  FoodItem? findById(String id) {
    for (final i in _items) {
      if (i.id == id) return i;
    }
    return null;
  }

  // ── Aggregates ───────────────────────────────────────────────────────────

  int get totalCount => _items.length;

  int get inStockCount =>
      _items.where((e) => e.inStock).length;

  int get runningLowCount =>
      _items.where((e) => e.isRunningLow).length;

  int get outOfStockCount =>
      _items.where((e) => e.isOutOfStock).length;

  int get expiringSoonCount => _items
      .where((e) =>
          e.inStock &&
          (e.freshness == FreshnessStatus.warning ||
              e.freshness == FreshnessStatus.critical))
      .length;

  int get expiredCount =>
      _items.where((e) => e.inStock && e.freshness == FreshnessStatus.expired).length;

  /// 0..100 overall freshness score, weighting fresh items positively and
  /// expiring / expired items negatively.
  int get freshnessScore {
    if (_items.isEmpty) return 100;
    final active = _items.where((e) => e.inStock).toList();
    if (active.isEmpty) return 0;
    double score = 0;
    for (final item in active) {
      switch (item.freshness) {
        case FreshnessStatus.fresh:
          score += 100;
          break;
        case FreshnessStatus.warning:
          score += 55;
          break;
        case FreshnessStatus.critical:
          score += 20;
          break;
        case FreshnessStatus.expired:
          score += 0;
          break;
      }
    }
    return (score / active.length).round().clamp(0, 100);
  }

  /// Items expiring within [days], soonest first.
  List<FoodItem> expiringWithin(int days) {
    return _items
        .where((e) =>
            e.inStock &&
            e.daysLeft <= days &&
            e.freshness != FreshnessStatus.expired)
        .toList()
      ..sort((a, b) => a.expiryDate.compareTo(b.expiryDate));
  }

  /// Items grouped by category, with each group sorted by expiry (soonest first).
  Map<String, List<FoodItem>> groupedByCategory() {
    final map = <String, List<FoodItem>>{};
    for (final item in _items) {
      map.putIfAbsent(item.categoryId, () => []).add(item);
    }
    for (final list in map.values) {
      list.sort((a, b) => a.expiryDate.compareTo(b.expiryDate));
    }
    return map;
  }

  /// Names of currently in-stock pantry items (lowercased), for recipe matching.
  Set<String> get inStockNames =>
      _items.where((e) => e.inStock).map((e) => e.name.toLowerCase()).toSet();
}
