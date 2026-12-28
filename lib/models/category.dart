import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';

/// Top-level food categories used to group pantry items, matching the
/// "Vegetables / Dairy & Yogurts / Meats & Proteins" grouping in the design.
class FoodCategory {
  final String id;
  final String name;
  final IconData icon;
  final Color tileColor;
  final Color iconColor;

  const FoodCategory({
    required this.id,
    required this.name,
    required this.icon,
    required this.tileColor,
    required this.iconColor,
  });

  static const vegetables = FoodCategory(
    id: 'vegetables',
    name: 'Vegetables',
    icon: Icons.eco_rounded,
    tileColor: AppColors.tileMint,
    iconColor: AppColors.forestGreen,
  );

  static const dairy = FoodCategory(
    id: 'dairy',
    name: 'Dairy & Yogurts',
    icon: Icons.water_drop_rounded,
    tileColor: AppColors.tileBlue,
    iconColor: Color(0xFF1F5D7A),
  );

  static const meat = FoodCategory(
    id: 'meat',
    name: 'Meats & Proteins',
    icon: Icons.set_meal_rounded,
    tileColor: AppColors.tilePeach,
    iconColor: Color(0xFFB5440E),
  );

  static const fruits = FoodCategory(
    id: 'fruits',
    name: 'Fruits',
    icon: Icons.local_florist_rounded,
    tileColor: AppColors.tileRose,
    iconColor: Color(0xFFC0392B),
  );

  static const grains = FoodCategory(
    id: 'grains',
    name: 'Grains & Bakery',
    icon: Icons.breakfast_dining_rounded,
    tileColor: AppColors.tileLavender,
    iconColor: Color(0xFF6B4E9B),
  );

  static const pantry = FoodCategory(
    id: 'pantry',
    name: 'Pantry Staples',
    icon: Icons.inventory_2_rounded,
    tileColor: AppColors.lightBlueTint,
    iconColor: Color(0xFF1F5D7A),
  );

  static const beverages = FoodCategory(
    id: 'beverages',
    name: 'Beverages',
    icon: Icons.local_drink_rounded,
    tileColor: AppColors.tileBlue,
    iconColor: Color(0xFF1F5D7A),
  );

  static const frozen = FoodCategory(
    id: 'frozen',
    name: 'Frozen',
    icon: Icons.ac_unit_rounded,
    tileColor: AppColors.tileBlue,
    iconColor: Color(0xFF1F5D7A),
  );

  static const condiments = FoodCategory(
    id: 'condiments',
    name: 'Condiments & Sauces',
    icon: Icons.blender_rounded,
    tileColor: AppColors.tilePeach,
    iconColor: Color(0xFFB5440E),
  );

  static const other = FoodCategory(
    id: 'other',
    name: 'Other',
    icon: Icons.category_rounded,
    tileColor: AppColors.lightBlueTint,
    iconColor: AppColors.textSecondary,
  );

  static const List<FoodCategory> all = [
    vegetables,
    dairy,
    meat,
    fruits,
    grains,
    pantry,
    beverages,
    frozen,
    condiments,
    other,
  ];

  static FoodCategory byId(String id) {
    return all.firstWhere(
      (c) => c.id == id,
      orElse: () => other,
    );
  }

  String toJson() => id;
}
