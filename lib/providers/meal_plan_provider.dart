import 'package:flutter/foundation.dart';

import '../core/utils/date_utils.dart';
import '../models/meal_plan.dart';
import '../models/recipe.dart';
import '../services/meal_plan_service.dart';

class MealPlanProvider extends ChangeNotifier {
  final _service = MealPlanService.instance;

  List<MealEntry> get entries => _service.entries;
  bool get isLoaded => _service.isLoaded;
  int get mealsCookedCount => _service.mealsCookedCount;

  Future<void> load() async {
    await _service.load();
    notifyListeners();
  }

  Future<MealEntry> add({
    required DateTime date,
    required MealType mealType,
    required String recipeId,
    required String recipeTitle,
  }) async {
    final entry = await _service.add(
      date: date,
      mealType: mealType,
      recipeId: recipeId,
      recipeTitle: recipeTitle,
    );
    notifyListeners();
    return entry;
  }

  Future<void> remove(String id) async {
    await _service.remove(id);
    notifyListeners();
  }

  Future<void> toggleCooked(String id) async {
    await _service.toggleCooked(id);
    notifyListeners();
  }

  List<MealEntry> forDay(DateTime day) => _service.forDay(day);
  List<MealEntry> forWeek(DateTime anyDayInWeek) => _service.forWeek(anyDayInWeek);

  int plannedForWeek(DateTime anyDayInWeek) =>
      _service.plannedForWeek(anyDayInWeek);

  /// Whether a meal slot on [day] for [type] is already taken.
  bool slotTaken(DateTime day, MealType type) {
    final start = AppDateUtils.startOfDay(day);
    return entries.any((e) =>
        AppDateUtils.isSameDay(e.date, start) && e.mealType == type);
  }
}
