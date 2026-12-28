import 'package:flutter/foundation.dart';

import '../models/food_item.dart';
import '../models/freshness.dart';
import '../services/pantry_service.dart';

class PantryProvider extends ChangeNotifier {
  final _service = PantryService.instance;

  List<FoodItem> get items => _service.items;
  bool get isLoaded => _service.isLoaded;

  // Aggregates delegated to the service.
  int get totalCount => _service.totalCount;
  int get inStockCount => _service.inStockCount;
  int get runningLowCount => _service.runningLowCount;
  int get outOfStockCount => _service.outOfStockCount;
  int get expiringSoonCount => _service.expiringSoonCount;
  int get expiredCount => _service.expiredCount;
  int get freshnessScore => _service.freshnessScore;

  Future<void> load() async {
    await _service.load();
    notifyListeners();
  }

  Future<FoodItem> addItem(FoodItem item) async {
    final saved = await _service.addItem(item);
    notifyListeners();
    return saved;
  }

  Future<void> updateItem(FoodItem item) async {
    await _service.updateItem(item);
    notifyListeners();
  }

  Future<void> deleteItem(String id) async {
    await _service.deleteItem(id);
    notifyListeners();
  }

  Future<void> markUsed(String id) async {
    await _service.markUsed(id);
    notifyListeners();
  }

  Future<void> adjustQuantity(String id, double delta) async {
    await _service.adjustQuantity(id, delta);
    notifyListeners();
  }

  FoodItem? findById(String id) => _service.findById(id);

  List<FoodItem> expiringWithin(int days) => _service.expiringWithin(days);

  Map<String, List<FoodItem>> groupedByCategory() =>
      _service.groupedByCategory();

  /// Items filtered by an inventory filter chip ("in stock", "low", "out").
  List<FoodItem> filtered(PantryFilter filter) {
    switch (filter) {
      case PantryFilter.all:
        return items;
      case PantryFilter.inStock:
        return items.where((e) => e.inStock).toList();
      case PantryFilter.lowStock:
        return items.where((e) => e.isRunningLow).toList();
      case PantryFilter.outOfStock:
        return items.where((e) => e.isOutOfStock).toList();
      case PantryFilter.expiring:
        return items
            .where((e) =>
                e.inStock &&
                (e.freshness == FreshnessStatus.warning ||
                    e.freshness == FreshnessStatus.critical ||
                    e.freshness == FreshnessStatus.expired))
            .toList();
    }
  }
}

enum PantryFilter { all, inStock, lowStock, outOfStock, expiring }
