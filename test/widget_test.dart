import 'package:flutter_test/flutter_test.dart';

import 'package:freshflow/models/food_item.dart';
import 'package:freshflow/models/freshness.dart';
import 'package:freshflow/models/meal_plan.dart';

void main() {
  group('computeFreshness', () {
    test('negative days → expired', () {
      expect(computeFreshness(-1), FreshnessStatus.expired);
      expect(computeFreshness(-5), FreshnessStatus.expired);
    });

    test('zero days → critical (expires today)', () {
      expect(computeFreshness(0), FreshnessStatus.critical);
    });

    test('1..3 days → warning band', () {
      expect(computeFreshness(1), FreshnessStatus.warning);
      expect(computeFreshness(3), FreshnessStatus.warning);
    });

    test('>= 4 days → fresh', () {
      expect(computeFreshness(4), FreshnessStatus.fresh);
      expect(computeFreshness(30), FreshnessStatus.fresh);
    });
  });

  group('FoodItem', () {
    FoodItem item({int expiryInDays = 10, double qty = 2, double restock = 1}) {
      return FoodItem(
        id: 'test',
        name: 'Milk',
        categoryId: 'dairy',
        quantity: qty,
        unit: QuantityUnit.liters,
        addedDate: DateTime.now(),
        expiryDate: DateTime.now().add(Duration(days: expiryInDays)),
        restockThreshold: restock,
      );
    }

    test('in stock when qty > 0 and not used', () {
      expect(item(qty: 2).inStock, isTrue);
      expect(item(qty: 0).inStock, isFalse);
    });

    test('out of stock when qty <= 0 and not used', () {
      expect(item(qty: 0).isOutOfStock, isTrue);
      expect(item(qty: 1).isOutOfStock, isFalse);
    });

    test('running low when qty <= restock threshold', () {
      expect(item(qty: 1, restock: 2).isRunningLow, isTrue);
      expect(item(qty: 5, restock: 2).isRunningLow, isFalse);
    });

    test('to/from JSON round-trips core fields', () {
      final original = item(qty: 3, expiryInDays: 7);
      final json = original.toJson();
      final restored = FoodItem.fromJson(json);
      expect(restored.name, original.name);
      expect(restored.categoryId, original.categoryId);
      expect(restored.quantity, original.quantity);
      expect(restored.unit, original.unit);
      expect(restored.daysLeft, original.daysLeft);
    });
  });

  group('MealEntry', () {
    final validEntry = {
      'id': 'meal-1',
      'date': '2026-12-21T00:00:00.000',
      'mealType': 'lunch',
      'recipeId': 'recipe-1',
      'recipeTitle': 'Lunch',
      'cooked': true,
    };

    test('loads valid persisted data', () {
      final entry = MealEntry.fromJson(validEntry);

      expect(entry.id, 'meal-1');
      expect(entry.date, DateTime(2026, 12, 21));
      expect(entry.mealType, MealType.lunch);
      expect(entry.recipeId, 'recipe-1');
      expect(entry.recipeTitle, 'Lunch');
      expect(entry.cooked, isTrue);
    });

    test('rejects entries with an invalid date', () {
      expect(
        () => MealEntry.fromJson({...validEntry, 'date': 'not-a-date'}),
        throwsFormatException,
      );
    });

    test('uses defaults for optional fields with invalid types', () {
      final entry = MealEntry.fromJson({
        ...validEntry,
        'mealType': 1,
        'cooked': 'true',
      });

      expect(entry.mealType, MealType.dinner);
      expect(entry.cooked, isFalse);
    });
  });
}
