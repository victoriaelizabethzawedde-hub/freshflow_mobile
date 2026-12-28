import '../models/food_item.dart';
import '../models/recipe.dart';

/// Built-in recipe catalogue used by [RecipeService] for ingredient-based
/// recipe generation. These seed recipes give the app real, cookable content
/// out of the box; users' custom recipes are merged on top at runtime.
class SeedData {
  SeedData._();

  static const List<Recipe> recipes = [
    Recipe(
      id: 'recipe_veg_stir_fry',
      title: 'Garden Vegetable Stir-Fry',
      description:
          'A quick weeknight stir-fry that uses up whatever vegetables are '
          'nearing their expiry. Crunchy, savoury and ready in fifteen minutes.',
      minutes: 15,
      servings: 2,
      difficulty: 'Easy',
      mealTypes: [MealType.lunch, MealType.dinner],
      dietaryTags: ['vegetarian', 'vegan', 'gluten_free', 'dairy_free'],
      calories: 320,
      ingredients: [
        RecipeIngredient(name: 'broccoli', amount: 1, unit: 'bunches', categoryId: 'vegetables'),
        RecipeIngredient(name: 'bell pepper', amount: 2, unit: 'pcs', categoryId: 'vegetables'),
        RecipeIngredient(name: 'carrot', amount: 2, unit: 'pcs', categoryId: 'vegetables'),
        RecipeIngredient(name: 'garlic', amount: 3, unit: 'pcs', categoryId: 'vegetables'),
        RecipeIngredient(name: 'soy sauce', amount: 2, unit: 'tablespoons', categoryId: 'condiments'),
        RecipeIngredient(name: 'sesame oil', amount: 1, unit: 'tablespoons', categoryId: 'condiments'),
        RecipeIngredient(name: 'rice', amount: 1, unit: 'cups', categoryId: 'grains'),
      ],
      steps: [
        'Cook 1 cup of rice according to packet instructions and keep warm.',
        'Chop the broccoli, bell peppers and carrots into bite-sized pieces.',
        'Heat sesame oil in a wok over high heat; add garlic and sizzle for 20 seconds.',
        'Toss in the hardest vegetables first (carrots, then broccoli), stir-fry 3 minutes.',
        'Add bell peppers, then soy sauce; stir-fry another 2 minutes until just tender.',
        'Serve over the cooked rice.',
      ],
    ),
    Recipe(
      id: 'recipe_tomato_pasta',
      title: '15-Minute Tomato Basil Pasta',
      description:
          'A pantry-friendly classic. Uses tinned tomatoes and dry pasta — '
          'ideal when the fridge is light but the cupboard is stocked.',
      minutes: 15,
      servings: 2,
      difficulty: 'Easy',
      mealTypes: [MealType.dinner],
      dietaryTags: ['vegetarian'],
      calories: 540,
      ingredients: [
        RecipeIngredient(name: 'pasta', amount: 200, unit: 'grams', categoryId: 'grains'),
        RecipeIngredient(name: 'canned tomatoes', amount: 1, unit: 'cans', categoryId: 'pantry'),
        RecipeIngredient(name: 'garlic', amount: 2, unit: 'pcs', categoryId: 'vegetables'),
        RecipeIngredient(name: 'basil', amount: 1, unit: 'bunches', categoryId: 'vegetables'),
        RecipeIngredient(name: 'olive oil', amount: 2, unit: 'tablespoons', categoryId: 'condiments'),
        RecipeIngredient(name: 'parmesan', amount: 30, unit: 'grams', categoryId: 'dairy'),
      ],
      steps: [
        'Boil salted water and cook the pasta until al dente.',
        'Meanwhile, gently fry sliced garlic in olive oil for 30 seconds.',
        'Pour in the canned tomatoes, simmer 8 minutes, season with salt.',
        'Drain pasta and toss through the sauce with torn basil leaves.',
        'Finish with grated parmesan and serve immediately.',
      ],
    ),
    Recipe(
      id: 'recipe_chicken_rice_bowl',
      title: 'One-Pan Chicken & Rice Bowl',
      description:
          'A protein-forward dinner that pairs chicken breast with pantry '
          'rice and whatever vegetables are fresh. Single pan means less waste.',
      minutes: 30,
      servings: 2,
      difficulty: 'Medium',
      mealTypes: [MealType.dinner],
      dietaryTags: ['dairy_free'],
      calories: 610,
      ingredients: [
        RecipeIngredient(name: 'chicken breast', amount: 2, unit: 'pcs', categoryId: 'meat'),
        RecipeIngredient(name: 'rice', amount: 1, unit: 'cups', categoryId: 'grains'),
        RecipeIngredient(name: 'onion', amount: 1, unit: 'pcs', categoryId: 'vegetables'),
        RecipeIngredient(name: 'garlic', amount: 2, unit: 'pcs', categoryId: 'vegetables'),
        RecipeIngredient(name: 'spinach', amount: 2, unit: 'cups', categoryId: 'vegetables'),
        RecipeIngredient(name: 'soy sauce', amount: 2, unit: 'tablespoons', categoryId: 'condiments'),
      ],
      steps: [
        'Dice the chicken and season with salt and pepper.',
        'Sear chicken in a hot pan with a splash of oil, 5 minutes, then remove.',
        'Soften chopped onion and garlic in the same pan for 3 minutes.',
        'Add rice and 2 cups of water; bring to a boil, cover, simmer 12 minutes.',
        'Stir spinach and chicken back in; cook 3 more minutes until rice is tender.',
        'Drizzle soy sauce over the top and serve.',
      ],
    ),
    Recipe(
      id: 'recipe_yogurt_smoothie',
      title: 'Berry Yogurt Smoothie',
      description:
          'A five-minute breakfast that rescues yoghurt and soft fruit '
          'before they turn. Naturally sweet — no added sugar needed.',
      minutes: 5,
      servings: 1,
      difficulty: 'Easy',
      mealTypes: [MealType.breakfast, MealType.snack],
      dietaryTags: ['vegetarian', 'gluten_free'],
      calories: 240,
      ingredients: [
        RecipeIngredient(name: 'greek yogurt', amount: 150, unit: 'grams', categoryId: 'dairy'),
        RecipeIngredient(name: 'mixed berries', amount: 1, unit: 'cups', categoryId: 'fruits'),
        RecipeIngredient(name: 'banana', amount: 1, unit: 'pcs', categoryId: 'fruits'),
        RecipeIngredient(name: 'honey', amount: 1, unit: 'tablespoons', categoryId: 'condiments'),
      ],
      steps: [
        'Add yoghurt, berries, banana and honey to a blender.',
        'Blend until smooth, about 45 seconds.',
        'Pour into a glass and enjoy immediately.',
      ],
    ),
    Recipe(
      id: 'recipe_veg_omelette',
      title: 'Cheese & Spinach Omelette',
      description:
          'A protein-packed breakfast that uses eggs, cheese and wilting '
          'spinach. Ready in under ten minutes for one.',
      minutes: 10,
      servings: 1,
      difficulty: 'Easy',
      mealTypes: [MealType.breakfast],
      dietaryTags: ['vegetarian', 'gluten_free', 'low_sodium'],
      calories: 380,
      ingredients: [
        RecipeIngredient(name: 'eggs', amount: 3, unit: 'pcs', categoryId: 'dairy'),
        RecipeIngredient(name: 'spinach', amount: 1, unit: 'cups', categoryId: 'vegetables'),
        RecipeIngredient(name: 'cheddar', amount: 30, unit: 'grams', categoryId: 'dairy'),
        RecipeIngredient(name: 'butter', amount: 1, unit: 'tablespoons', categoryId: 'dairy'),
      ],
      steps: [
        'Whisk the eggs with a pinch of salt and pepper.',
        'Melt butter in a non-stick pan over medium-low heat.',
        'Pour in the eggs, scatter spinach and grated cheddar over half.',
        'Once the base sets, fold the omelette in half and slide onto a plate.',
      ],
    ),
    Recipe(
      id: 'recipe_salmon_greens',
      title: 'Pan-Seared Salmon with Greens',
      description:
          'A heart-healthy pescatarian dinner. Salmon fillet with sautéed '
          'leafy greens — rich in omega-3 and on the table in twenty minutes.',
      minutes: 20,
      servings: 2,
      difficulty: 'Medium',
      mealTypes: [MealType.dinner],
      dietaryTags: ['pescatarian', 'gluten_free', 'dairy_free', 'low_sodium'],
      calories: 480,
      ingredients: [
        RecipeIngredient(name: 'salmon fillet', amount: 2, unit: 'pcs', categoryId: 'meat'),
        RecipeIngredient(name: 'spinach', amount: 4, unit: 'cups', categoryId: 'vegetables'),
        RecipeIngredient(name: 'lemon', amount: 1, unit: 'pcs', categoryId: 'fruits'),
        RecipeIngredient(name: 'olive oil', amount: 2, unit: 'tablespoons', categoryId: 'condiments'),
        RecipeIngredient(name: 'garlic', amount: 2, unit: 'pcs', categoryId: 'vegetables'),
      ],
      steps: [
        'Pat salmon dry, season with salt and pepper.',
        'Heat olive oil in a pan; place salmon skin-side down, press gently.',
        'Cook 4 minutes skin-side down, flip, cook 3 more minutes; rest.',
        'In the same pan, wilt spinach with sliced garlic, 2 minutes.',
        'Plate greens, top with salmon, finish with a squeeze of lemon.',
      ],
    ),
    Recipe(
      id: 'recipe_mushroom_risotto',
      title: 'Creamy Mushroom Risotto',
      description:
          'A comforting vegetarian risotto that turns leftover mushrooms and '
          'pantry arborio rice into a rich, slow-stirred dinner.',
      minutes: 35,
      servings: 2,
      difficulty: 'Medium',
      mealTypes: [MealType.dinner],
      dietaryTags: ['vegetarian', 'gluten_free'],
      calories: 560,
      ingredients: [
        RecipeIngredient(name: 'arborio rice', amount: 1, unit: 'cups', categoryId: 'grains'),
        RecipeIngredient(name: 'mushrooms', amount: 250, unit: 'grams', categoryId: 'vegetables'),
        RecipeIngredient(name: 'onion', amount: 1, unit: 'pcs', categoryId: 'vegetables'),
        RecipeIngredient(name: 'parmesan', amount: 40, unit: 'grams', categoryId: 'dairy'),
        RecipeIngredient(name: 'butter', amount: 2, unit: 'tablespoons', categoryId: 'dairy'),
        RecipeIngredient(name: 'vegetable stock', amount: 4, unit: 'cups', categoryId: 'pantry'),
      ],
      steps: [
        'Warm the stock in a small pot and keep it on a low simmer.',
        'Sauté chopped onion in butter until translucent, about 3 minutes.',
        'Add sliced mushrooms; cook until their liquid evaporates, 5 minutes.',
        'Stir in the rice, toast 1 minute, then add stock a ladle at a time, stirring.',
        'After ~18 minutes the rice is creamy; fold in parmesan and rest 2 minutes.',
      ],
    ),
    Recipe(
      id: 'recipe_veg_soup',
      title: 'Zero-Waste Vegetable Soup',
      description:
          'The perfect use-it-up recipe: throw in any vegetables past their '
          'prime. Blended smooth and gently spiced.',
      minutes: 30,
      servings: 4,
      difficulty: 'Easy',
      mealTypes: [MealType.lunch, MealType.dinner],
      dietaryTags: ['vegetarian', 'vegan', 'gluten_free', 'dairy_free', 'low_sodium'],
      calories: 180,
      ingredients: [
        RecipeIngredient(name: 'carrot', amount: 3, unit: 'pcs', categoryId: 'vegetables'),
        RecipeIngredient(name: 'potato', amount: 2, unit: 'pcs', categoryId: 'vegetables'),
        RecipeIngredient(name: 'onion', amount: 1, unit: 'pcs', categoryId: 'vegetables'),
        RecipeIngredient(name: 'garlic', amount: 3, unit: 'pcs', categoryId: 'vegetables'),
        RecipeIngredient(name: 'tomato', amount: 3, unit: 'pcs', categoryId: 'vegetables'),
        RecipeIngredient(name: 'vegetable stock', amount: 4, unit: 'cups', categoryId: 'pantry'),
        RecipeIngredient(name: 'olive oil', amount: 2, unit: 'tablespoons', categoryId: 'condiments'),
      ],
      steps: [
        'Roughly chop all the vegetables — no need to be neat.',
        'Sweat onion and garlic in olive oil for 3 minutes.',
        'Add the rest of the vegetables and stock; bring to a boil.',
        'Simmer 20 minutes until everything is tender.',
        'Blend smooth with a stick blender, season, and serve.',
      ],
    ),
  ];

  /// A representative starter pantry so the home screen is populated on
  /// first launch (with a realistic mix of fresh / warning / out-of-stock).
  static List<FoodItem> samplePantry(String Function() idFactory) {
    final now = DateTime.now();
    FoodItem item(
      String id,
      String name,
      String cat,
      double qty,
      QuantityUnit unit,
      int expiryInDays, {
      double restock = 1,
      double? price,
    }) {
      return FoodItem(
        id: id,
        name: name,
        categoryId: cat,
        quantity: qty,
        unit: unit,
        addedDate: now.subtract(const Duration(days: 3)),
        expiryDate: now.add(Duration(days: expiryInDays)),
        restockThreshold: restock,
        price: price,
      );
    }

    return [
      item('seed_broccoli', 'Broccoli', 'vegetables', 1, QuantityUnit.bunches, 4, price: 2.4),
      item('seed_bell_pepper', 'Bell Pepper', 'vegetables', 3, QuantityUnit.pieces, 6, price: 1.8),
      item('seed_carrot', 'Carrot', 'vegetables', 5, QuantityUnit.pieces, 10, price: 1.2),
      item('seed_garlic', 'Garlic', 'vegetables', 1, QuantityUnit.pieces, 21),
      item('seed_onion', 'Onion', 'vegetables', 4, QuantityUnit.pieces, 14),
      item('seed_spinach', 'Spinach', 'vegetables', 2, QuantityUnit.bunches, 2, restock: 1, price: 2.0),
      item('seed_mushrooms', 'Mushrooms', 'vegetables', 250, QuantityUnit.grams, 3, price: 2.6),
      item('seed_tomato', 'Tomato', 'vegetables', 6, QuantityUnit.pieces, 1, price: 1.5),
      item('seed_greek_yogurt', 'Greek Yogurt', 'dairy', 150, QuantityUnit.grams, 5, price: 2.2),
      item('seed_cheddar', 'Cheddar', 'dairy', 200, QuantityUnit.grams, 12, price: 3.1),
      item('seed_parmesan', 'Parmesan', 'dairy', 80, QuantityUnit.grams, 18, price: 4.0),
      item('seed_milk', 'Milk', 'dairy', 0, QuantityUnit.liters, 0, restock: 1, price: 1.4),
      item('seed_eggs', 'Eggs', 'dairy', 6, QuantityUnit.pieces, 9, price: 2.5),
      item('seed_butter', 'Butter', 'dairy', 1, QuantityUnit.packs, 20, price: 2.0),
      item('seed_chicken_breast', 'Chicken Breast', 'meat', 2, QuantityUnit.pieces, 2, price: 5.4),
      item('seed_salmon_fillet', 'Salmon Fillet', 'meat', 2, QuantityUnit.pieces, 1, price: 6.8),
      item('seed_ground_beef', 'Ground Beef', 'meat', 0, QuantityUnit.packs, -1, restock: 1, price: 4.5),
      item('seed_banana', 'Banana', 'fruits', 4, QuantityUnit.pieces, 3, price: 0.8),
      item('seed_mixed_berries', 'Mixed Berries', 'fruits', 1, QuantityUnit.packs, 2, price: 3.2),
      item('seed_lemon', 'Lemon', 'fruits', 2, QuantityUnit.pieces, 14),
      item('seed_rice', 'Rice', 'grains', 1, QuantityUnit.packs, 180, price: 1.6),
      item('seed_pasta', 'Pasta', 'grains', 500, QuantityUnit.grams, 120, price: 1.2),
      item('seed_bread', 'Bread', 'grains', 1, QuantityUnit.packs, 4, price: 1.0),
      item('seed_arborio', 'Arborio Rice', 'grains', 1, QuantityUnit.packs, 180, price: 2.0),
      item('seed_canned_tomatoes', 'Canned Tomatoes', 'pantry', 3, QuantityUnit.cans, 300, price: 0.9),
      item('seed_vegetable_stock', 'Vegetable Stock', 'pantry', 1, QuantityUnit.packs, 200, price: 1.4),
      item('seed_soy_sauce', 'Soy Sauce', 'condiments', 1, QuantityUnit.packs, 365, price: 2.2),
      item('seed_olive_oil', 'Olive Oil', 'condiments', 1, QuantityUnit.packs, 365, price: 5.0),
      item('seed_sesame_oil', 'Sesame Oil', 'condiments', 1, QuantityUnit.packs, 240, price: 4.2),
      item('seed_honey', 'Honey', 'condiments', 1, QuantityUnit.packs, 365, price: 3.5),
    ];
  }
}
