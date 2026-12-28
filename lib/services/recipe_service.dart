import '../models/recipe.dart';
import 'pantry_service.dart';
import 'seed_data.dart';
import 'storage_service.dart';
import '../core/constants/app_constants.dart';

/// Result of matching a recipe against the live pantry.
class RecipeMatch {
  final Recipe recipe;
  final List<String> availableIngredients;
  final List<String> missingIngredients;
  final double matchFraction; // 0..1

  const RecipeMatch({
    required this.recipe,
    required this.availableIngredients,
    required this.missingIngredients,
    required this.matchFraction,
  });

  int get availableCount => availableIngredients.length;
  int get missingCount => missingIngredients.length;

  /// "Ready to cook" when every ingredient is available.
  bool get canCook => missingIngredients.isEmpty;

  String get matchLabel {
    if (canCook) return 'Ready to cook';
    final pct = (matchFraction * 100).round();
    return '$pct% in pantry';
  }
}

/// Recipe engine: ingredient-based recipe generation. Matches the seed
/// catalogue (plus user recipes) against the live pantry and ranks by how
/// many ingredients are on hand.
class RecipeService {
  RecipeService._();
  static final RecipeService instance = RecipeService._();

  final _storage = StorageService.instance;
  final _pantry = PantryService.instance;

  List<Recipe> _userRecipes = [];
  List<Recipe> get allRecipes => [...SeedData.recipes, ..._userRecipes];

  bool _loaded = false;
  bool get isLoaded => _loaded;

  Future<void> load() async {
    if (_loaded) return;
    final json = await _storage.readList(AppConstants.recipesFile);
    _userRecipes = json.map(Recipe.fromJson).toList();
    _loaded = true;
  }

  Future<void> _persist() async {
    await _storage.writeList(
      AppConstants.recipesFile,
      _userRecipes.map((e) => e.toJson()).toList(),
    );
  }

  Recipe? findById(String id) {
    for (final r in allRecipes) {
      if (r.id == id) return r;
    }
    return null;
  }

  // ── Matching ──────────────────────────────────────────────────────────────

  /// Match a single ingredient name against the in-stock pantry. Uses
  /// substring matching so "tomato" matches "Cherry Tomatoes".
  bool _isAvailable(String ingredientName, Set<String> pantryNames) {
    final needle = ingredientName.toLowerCase().trim();
    if (needle.isEmpty) return false;
    for (final pantry in pantryNames) {
      if (pantry == needle) return true;
      if (pantry.contains(needle) || needle.contains(pantry)) return true;
    }
    return false;
  }

  /// Returns a [RecipeMatch] for [recipe] against the current pantry.
  RecipeMatch match(Recipe recipe, {Set<String>? pantryNames}) {
    final names = pantryNames ?? _pantry.inStockNames;
    final available = <String>[];
    final missing = <String>[];
    for (final ing in recipe.ingredients) {
      if (_isAvailable(ing.name, names)) {
        available.add(ing.name);
      } else {
        missing.add(ing.name);
      }
    }
    final total = recipe.ingredients.length;
    final frac = total == 0 ? 0.0 : available.length / total;
    return RecipeMatch(
      recipe: recipe,
      availableIngredients: available,
      missingIngredients: missing,
      matchFraction: frac,
    );
  }

  /// Ranked list of recipe matches. Best matches (highest availability,
  /// fewest missing) first. Optionally filter by dietary prefs and meal type.
  List<RecipeMatch> rankedMatches({
      Set<String>? dietaryPrefs,
      MealType? mealType,
      bool onlyCookable = false,
    }) {
    final prefs = dietaryPrefs ?? const {};
    final names = _pantry.inStockNames;
    var matches = allRecipes
        .where((r) => r.matchesDiet(prefs))
        .where((r) => mealType == null || r.mealTypes.contains(mealType))
        .map((r) => match(r, pantryNames: names))
        .toList();
    if (onlyCookable) {
      matches = matches.where((m) => m.canCook).toList();
    }
    matches.sort((a, b) {
      // Cookable first, then by match fraction, then by fewest missing.
      final cookCmp = (b.canCook ? 1 : 0) - (a.canCook ? 1 : 0);
      if (cookCmp != 0) return -cookCmp;
      final fracCmp = b.matchFraction.compareTo(a.matchFraction);
      if (fracCmp != 0) return fracCmp;
      return a.missingCount.compareTo(b.missingCount);
    });
    return matches;
  }

  /// The set of ingredient names missing across a list of matches — used to
  /// auto-compile a shopping list from planned recipes.
  Set<String> missingFor(List<RecipeMatch> matches) {
    final set = <String>{};
    for (final m in matches) {
      set.addAll(m.missingIngredients);
    }
    return set;
  }

  // ── Custom recipes ────────────────────────────────────────────────────────

  Future<Recipe> addRecipe(Recipe recipe) async {
    _userRecipes = [..._userRecipes, recipe];
    await _persist();
    return recipe;
  }
}
