import 'dart:developer' as developer;

import 'package:uuid/uuid.dart';

import '../core/constants/app_constants.dart';
import '../core/utils/date_utils.dart';
import '../models/meal_plan.dart';
import '../models/recipe.dart';
import 'storage_service.dart';

/// Weekly meal planner: add / remove / toggle-cooked meal entries per day.
class MealPlanService {
  MealPlanService._();
  static final MealPlanService instance = MealPlanService._();

  final _uuid = const Uuid();
  final _storage = StorageService.instance;

  List<MealEntry> _entries = [];
  List<MealEntry> get entries => List.unmodifiable(_entries);

  bool _loaded = false;
  bool get isLoaded => _loaded;

  Future<void> load() async {
    if (_loaded) return;
    final json = await _storage.readList(AppConstants.mealPlanFile);
    final entries = <MealEntry>[];
    for (var index = 0; index < json.length; index++) {
      try {
        entries.add(MealEntry.fromJson(json[index]));
      } on FormatException catch (error) {
        _logInvalidEntry(index, error);
      } on TypeError catch (error) {
        _logInvalidEntry(index, error);
      }
    }
    _entries = entries;
    _loaded = true;
  }

  void _logInvalidEntry(int index, Object error) {
    developer.log(
      'Skipping invalid meal plan entry at index $index: $error',
      name: 'MealPlanService',
      level: 900,
    );
  }

  Future<void> _persist() async {
    await _storage.writeList(
      AppConstants.mealPlanFile,
      _entries.map((e) => e.toJson()).toList(),
    );
  }

  // ── CRUD ──────────────────────────────────────────────────────────────────

  Future<MealEntry> add({
    required DateTime date,
    required MealType mealType,
    required String recipeId,
    required String recipeTitle,
  }) async {
    final entry = MealEntry(
      id: _uuid.v4(),
      date: AppDateUtils.startOfDay(date),
      mealType: mealType,
      recipeId: recipeId,
      recipeTitle: recipeTitle,
    );
    _entries = [..._entries, entry];
    await _persist();
    return entry;
  }

  Future<void> remove(String id) async {
    _entries = _entries.where((e) => e.id != id).toList();
    await _persist();
  }

  Future<void> toggleCooked(String id) async {
    _entries = _entries
        .map((e) => e.id == id ? e.copyWith(cooked: !e.cooked) : e)
        .toList();
    await _persist();
  }

  // ── Queries ───────────────────────────────────────────────────────────────

  List<MealEntry> forDay(DateTime day) {
    final start = AppDateUtils.startOfDay(day);
    return _entries
        .where((e) => AppDateUtils.isSameDay(e.date, start))
        .toList()
      ..sort((a, b) => a.mealType.index.compareTo(b.mealType.index));
  }

  List<MealEntry> forWeek(DateTime anyDayInWeek) {
    final start = AppDateUtils.startOfWeek(anyDayInWeek);
    final end = start.add(const Duration(days: 7));
    return _entries
        .where((e) => !e.date.isBefore(start) && e.date.isBefore(end))
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));
  }

  int get mealsCookedCount => _entries.where((e) => e.cooked).length;

  int plannedForWeek(DateTime anyDayInWeek) =>
      forWeek(anyDayInWeek).length;
}
