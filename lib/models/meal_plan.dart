import 'recipe.dart';

// Re-export so files that only import meal_plan.dart can also use
// MealType / MealTypeX / Recipe (Dart imports are NOT transitive).
export 'recipe.dart';

/// A planned recipe on a given day + meal slot.
class MealEntry {
  final String id;
  final DateTime date;
  final MealType mealType;
  final String recipeId;
  final String recipeTitle;
  final bool cooked;

  MealEntry({
    required this.id,
    required this.date,
    required this.mealType,
    required this.recipeId,
    required this.recipeTitle,
    this.cooked = false,
  });

  MealEntry copyWith({
    String? id,
    DateTime? date,
    MealType? mealType,
    String? recipeId,
    String? recipeTitle,
    bool? cooked,
  }) {
    return MealEntry(
      id: id ?? this.id,
      date: date ?? this.date,
      mealType: mealType ?? this.mealType,
      recipeId: recipeId ?? this.recipeId,
      recipeTitle: recipeTitle ?? this.recipeTitle,
      cooked: cooked ?? this.cooked,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date.toIso8601String(),
        'mealType': mealType.name,
        'recipeId': recipeId,
        'recipeTitle': recipeTitle,
        'cooked': cooked,
      };

  factory MealEntry.fromJson(Map<String, dynamic> json) {
    return MealEntry(
      id: json['id'] as String,
      date: DateTime.parse(json['date'] as String),
      mealType: MealTypeX.fromString(json['mealType'] as String?),
      recipeId: json['recipeId'] as String,
      recipeTitle: json['recipeTitle'] as String? ?? '',
      cooked: json['cooked'] as bool? ?? false,
    );
  }
}
