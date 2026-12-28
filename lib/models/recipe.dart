import '../core/constants/app_constants.dart';

/// A single ingredient required by a recipe, referenced by a canonical
/// name that is matched against pantry item names (case-insensitive).
class RecipeIngredient {
  final String name;
  final double amount;
  final String unit;
  final String? categoryId;

  const RecipeIngredient({
    required this.name,
    required this.amount,
    required this.unit,
    this.categoryId,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'amount': amount,
        'unit': unit,
        if (categoryId != null) 'categoryId': categoryId,
      };

  factory RecipeIngredient.fromJson(Map<String, dynamic> json) {
    return RecipeIngredient(
      name: json['name'] as String,
      amount: (json['amount'] as num?)?.toDouble() ?? 1,
      unit: json['unit'] as String? ?? 'pcs',
      categoryId: json['categoryId'] as String?,
    );
  }
}

/// Meal type a recipe can be slotted into on the planner.
enum MealType { breakfast, lunch, dinner, snack }

extension MealTypeX on MealType {
  String get label {
    switch (this) {
      case MealType.breakfast:
        return 'Breakfast';
      case MealType.lunch:
        return 'Lunch';
      case MealType.dinner:
        return 'Dinner';
      case MealType.snack:
        return 'Snack';
    }
  }

  static MealType fromString(String? s) {
    return MealType.values.firstWhere(
      (m) => m.name == s,
      orElse: () => MealType.dinner,
    );
  }
}

/// A cookable recipe. `availableCount` / `missingCount` and `matchFraction`
/// are computed at runtime by [RecipeService] against the live pantry.
class Recipe {
  final String id;
  final String title;
  final String description;
  final int minutes;
  final int servings;
  final String difficulty; // Easy / Medium / Hard
  final List<MealType> mealTypes;
  final List<String> dietaryTags;
  final List<String> steps;
  final List<RecipeIngredient> ingredients;
  final String? imageAsset;
  final int calories;

  const Recipe({
    required this.id,
    required this.title,
    required this.description,
    required this.minutes,
    required this.servings,
    required this.difficulty,
    required this.mealTypes,
    required this.dietaryTags,
    required this.steps,
    required this.ingredients,
    this.imageAsset,
    this.calories = 0,
  });

  /// Whether this recipe is compatible with the given dietary preferences.
  bool matchesDiet(Set<String> prefs) {
    if (prefs.contains(DietaryPref.vegan)) {
      return dietaryTags.contains(DietaryPref.vegan);
    }
    if (prefs.contains(DietaryPref.vegetarian)) {
      return dietaryTags.contains(DietaryPref.vegetarian) ||
          dietaryTags.contains(DietaryPref.vegan);
    }
    if (prefs.contains(DietaryPref.pescatarian)) {
      return dietaryTags.contains(DietaryPref.pescatarian) ||
          dietaryTags.contains(DietaryPref.vegetarian) ||
          dietaryTags.contains(DietaryPref.vegan);
    }
    if (prefs.contains(DietaryPref.glutenFree)) {
      return dietaryTags.contains(DietaryPref.glutenFree);
    }
    if (prefs.contains(DietaryPref.dairyFree)) {
      return dietaryTags.contains(DietaryPref.dairyFree);
    }
    if (prefs.contains(DietaryPref.noPeanuts)) {
      return dietaryTags.contains(DietaryPref.noPeanuts);
    }
    if (prefs.contains(DietaryPref.lowSodium)) {
      return dietaryTags.contains(DietaryPref.lowSodium);
    }
    return true;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'minutes': minutes,
        'servings': servings,
        'difficulty': difficulty,
        'mealTypes': mealTypes.map((m) => m.name).toList(),
        'dietaryTags': dietaryTags,
        'steps': steps,
        'ingredients': ingredients.map((e) => e.toJson()).toList(),
        if (imageAsset != null) 'imageAsset': imageAsset,
        'calories': calories,
      };

  factory Recipe.fromJson(Map<String, dynamic> json) {
    return Recipe(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      minutes: (json['minutes'] as num?)?.toInt() ?? 30,
      servings: (json['servings'] as num?)?.toInt() ?? 2,
      difficulty: json['difficulty'] as String? ?? 'Easy',
      mealTypes: (json['mealTypes'] as List<dynamic>? ?? [])
          .map((e) => MealTypeX.fromString(e as String))
          .toList(),
      dietaryTags:
          (json['dietaryTags'] as List<dynamic>? ?? []).cast<String>(),
      steps: (json['steps'] as List<dynamic>? ?? []).cast<String>(),
      ingredients: (json['ingredients'] as List<dynamic>? ?? const [])
          .map((e) => RecipeIngredient.fromJson(e as Map<String, dynamic>))
          .toList(),
      imageAsset: json['imageAsset'] as String?,
      calories: (json['calories'] as num?)?.toInt() ?? 0,
    );
  }
}
