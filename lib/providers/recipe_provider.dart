import 'package:flutter/foundation.dart';

import '../models/recipe.dart';
import '../services/recipe_service.dart';

class RecipeProvider extends ChangeNotifier {
  final _service = RecipeService.instance;

  bool get isLoaded => _service.isLoaded;

  Future<void> load() async {
    await _service.load();
    notifyListeners();
  }

  List<Recipe> get allRecipes => _service.allRecipes;

  Recipe? findById(String id) => _service.findById(id);

  RecipeMatch match(Recipe recipe) => _service.match(recipe);

  List<RecipeMatch> rankedMatches({
    Set<String>? dietaryPrefs,
    MealType? mealType,
    bool onlyCookable = false,
  }) =>
      _service.rankedMatches(
        dietaryPrefs: dietaryPrefs,
        mealType: mealType,
        onlyCookable: onlyCookable,
      );

  /// Number of recipes the user can cook right now with what's in the pantry.
  int get cookableCount =>
      rankedMatches(onlyCookable: true).length;

  /// The single best "use what you have" recipe (highest match, fewest missing).
  RecipeMatch? get topMatch {
    final list = rankedMatches();
    return list.isEmpty ? null : list.first;
  }

  Future<Recipe> addRecipe(Recipe recipe) async {
    final r = await _service.addRecipe(recipe);
    notifyListeners();
    return r;
  }
}
