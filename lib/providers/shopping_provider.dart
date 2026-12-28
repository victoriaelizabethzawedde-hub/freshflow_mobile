import 'package:flutter/foundation.dart';

import '../services/recipe_service.dart';
import '../services/shopping_service.dart';
import '../models/shopping_item.dart';

class ShoppingProvider extends ChangeNotifier {
  final _service = ShoppingService.instance;

  List<ShoppingItem> get items => _service.items;
  bool get isLoaded => _service.isLoaded;

  int get uncheckedCount => _service.uncheckedCount;
  int get checkedCount => _service.checkedCount;
  int get autoCount =>
      items.where((e) => e.source != ShoppingSource.manual).length;

  Future<void> load() async {
    await _service.load();
    notifyListeners();
  }

  Future<ShoppingItem> addManual({
    required String name,
    double quantity = 1,
    String unit = 'pcs',
    String? categoryId,
    String? note,
  }) async {
    final item = await _service.addManual(
      name: name,
      quantity: quantity,
      unit: unit,
      categoryId: categoryId,
      note: note,
    );
    notifyListeners();
    return item;
  }

  Future<void> toggleChecked(String id) async {
    await _service.toggleChecked(id);
    notifyListeners();
  }

  Future<void> remove(String id) async {
    await _service.remove(id);
    notifyListeners();
  }

  Future<void> clearChecked() async {
    await _service.clearChecked();
    notifyListeners();
  }

  Future<void> clearAll() async {
    await _service.clearAll();
    notifyListeners();
  }

  /// Recompiles the auto section of the list from the live pantry + planned
  /// recipe matches.
  Future<void> compileSmart({List<RecipeMatch>? plannedMatches}) async {
    await _service.compileSmart(plannedMatches: plannedMatches);
    notifyListeners();
  }
}
