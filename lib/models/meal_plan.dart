import 'recipe.dart';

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
        final id = json['id'];
        if (id is! String || id.isEmpty) {
          throw const FormatException('Meal entry is missing a valid id.');
        }

        final rawDate = json['date'];
        final date = rawDate is String ? DateTime.tryParse(rawDate) : null;
        if (date == null) {
          throw const FormatException('Meal entry is missing a valid date.');
        }

        final recipeId = json['recipeId'];
        if (recipeId is! String || recipeId.isEmpty) {
          throw const FormatException('Meal entry is missing a valid recipe id.');
        }

        final rawMealType = json['mealType'];
        final rawRecipeTitle = json['recipeTitle'];
        final rawCooked = json['cooked'];
    return MealEntry(
          id: id,
          date: date,
          mealType: MealTypeX.fromString(
            rawMealType is String ? rawMealType : null,
          ),
          recipeId: recipeId,
      recipeTitle: rawRecipeTitle is String ? rawRecipeTitle : '',
          cooked: rawCooked is bool ? rawCooked : false,
    );
  }
}
