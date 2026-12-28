import 'package:uuid/uuid.dart';

import '../core/constants/app_constants.dart';
import '../models/shopping_item.dart';
import 'pantry_service.dart';
import 'recipe_service.dart';
import 'storage_service.dart';

/// Compiles the smart shopping list: auto-adds items that are running low,
/// out of stock, or missing from planned recipes, and lets users add manual
/// entries. Checked items stay until cleared.
class ShoppingService {
  ShoppingService._();
  static final ShoppingService instance = ShoppingService._();

  final _uuid = const Uuid();
  final _storage = StorageService.instance;
  final _pantry = PantryService.instance;

  List<ShoppingItem> _items = [];
  List<ShoppingItem> get items => List.unmodifiable(_items);

  bool _loaded = false;
  bool get isLoaded => _loaded;

  Future<void> load() async {
    if (_loaded) return;
    final json = await _storage.readList(AppConstants.shoppingFile);
    _items = json.map(ShoppingItem.fromJson).toList();
    _loaded = true;
  }

  Future<void> _persist() async {
    await _storage.writeList(
      AppConstants.shoppingFile,
      _items.map((e) => e.toJson()).toList(),
    );
  }

  // ── CRUD ──────────────────────────────────────────────────────────────────

  Future<ShoppingItem> addManual({
    required String name,
    double quantity = 1,
    String unit = 'pcs',
    String? categoryId,
    String? note,
  }) async {
    final item = ShoppingItem(
      id: _uuid.v4(),
      name: name,
      quantity: quantity,
      unit: unit,
      categoryId: categoryId,
      source: ShoppingSource.manual,
      addedAt: DateTime.now(),
      note: note,
    );
    _items = [..._items, item];
    await _persist();
    return item;
  }

  Future<void> toggleChecked(String id) async {
    _items = _items
        .map((e) => e.id == id ? e.copyWith(checked: !e.checked) : e)
        .toList();
    await _persist();
  }

  Future<void> remove(String id) async {
    _items = _items.where((e) => e.id != id).toList();
    await _persist();
  }

  Future<void> clearChecked() async {
    _items = _items.where((e) => !e.checked).toList();
    await _persist();
  }

  Future<void> clearAll() async {
    _items = [];
    await _persist();
  }

  // ── Smart compilation ────────────────────────────────────────────────────

  /// Re-derives auto entries (running low, out of stock, recipe-missing) from
  /// the live pantry and any planned-recipe matches supplied. Manual entries
  /// are preserved. De-duplicated by lowercased name.
  Future<void> compileSmart({List<RecipeMatch>? plannedMatches}) async {
    final manual =
        _items.where((e) => e.source == ShoppingSource.manual).toList();
    final auto = <ShoppingItem>[];
    final seen = <String>{};
    final now = DateTime.now();

    void addAuto(String name, ShoppingSource source,
        {double qty = 1, String unit = 'pcs', String? categoryId}) {
      final key = name.toLowerCase();
      if (seen.contains(key)) return;
      seen.add(key);
      auto.add(ShoppingItem(
        id: _uuid.v4(),
        name: name,
        quantity: qty,
        unit: unit,
        categoryId: categoryId,
        source: source,
        addedAt: now,
      ));
    }

    for (final item in _pantry.items) {
      if (item.isOutOfStock) {
        addAuto(item.name, ShoppingSource.outOfStock,
            categoryId: item.categoryId);
      } else if (item.isRunningLow) {
        addAuto(item.name, ShoppingSource.runningLow,
            categoryId: item.categoryId);
      }
    }

    if (plannedMatches != null) {
      for (final match in plannedMatches) {
        for (final missing in match.missingIngredients) {
          addAuto(missing, ShoppingSource.recipeMissing);
        }
      }
    }

    _items = [...auto, ...manual];
    await _persist();
  }

  // ── Aggregates ────────────────────────────────────────────────────────────

  int get uncheckedCount => _items.where((e) => !e.checked).length;
  int get checkedCount => _items.where((e) => e.checked).length;
}
