import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../models/recipe.dart';
import '../../providers/recipe_provider.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/common/category_chip.dart';
import '../../widgets/common/layout.dart';
import '../../widgets/common/recipe_card.dart';
import 'generate_recipes_screen.dart';
import 'recipe_detail_screen.dart';

class RecipesScreen extends StatefulWidget {
  const RecipesScreen({super.key});

  @override
  State<RecipesScreen> createState() => _RecipesScreenState();
}

class _RecipesScreenState extends State<RecipesScreen> {
  int _mealFilter = 0; // 0 = all, 1..4 = meal types
  bool _cookOnly = false;

  static const _mealFilters = ['All', 'Breakfast', 'Lunch', 'Dinner', 'Snack'];

  MealType? _mealFromIndex(int i) {
    if (i == 0) return null;
    return MealType.values[i - 1];
  }

  @override
  Widget build(BuildContext context) {
    final recipes = context.watch<RecipeProvider>();
    final settings = context.watch<SettingsProvider>();

    final matches = recipes.rankedMatches(
      dietaryPrefs: settings.dietaryPrefs,
      mealType: _mealFromIndex(_mealFilter),
      onlyCookable: _cookOnly,
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Recipes',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: AppColors.mintGreen,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '${recipes.cookableCount} ready',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.successGreen,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            // Hero CTA
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _GenerateHero(
                cookable: recipes.cookableCount,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                      builder: (_) => const GenerateRecipesScreen()),
                ),
              ),
            ),
            const SizedBox(height: 14),
            FilterTabRow(
              labels: _mealFilters,
              selected: _mealFilter,
              onSelect: (i) => setState(() => _mealFilter = i),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  _ToggleChip(
                    label: 'Cookable now',
                    selected: _cookOnly,
                    onTap: () => setState(() => _cookOnly = !_cookOnly),
                  ),
                  const Spacer(),
                  Text(
                    '${matches.length} recipes',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: matches.isEmpty
                  ? const EmptyState(
                      icon: Icons.restaurant_menu_outlined,
                      title: 'No recipes match',
                      message:
                          'Try turning off the "Cookable now" filter or adding more pantry items.',
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                      itemCount: matches.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, i) {
                        final m = matches[i];
                        return RecipeMatchCard(
                          match: m,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) =>
                                  RecipeDetailScreen(recipeId: m.recipe.id),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GenerateHero extends StatelessWidget {
  final int cookable;
  final VoidCallback onTap;
  const _GenerateHero({required this.cookable, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: AppColors.heroGradient,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Generate Recipes',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    cookable > 0
                        ? '$cookable recipes ready from your pantry'
                        : 'Match your pantry to cookable meals',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white.withValues(alpha: 0.85),
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.auto_awesome_rounded,
                color: Colors.white, size: 24),
          ],
        ),
      ),
    );
  }
}

class _ToggleChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _ToggleChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.forestGreen
              : AppColors.inputFill,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              selected ? Icons.check_circle_rounded : Icons.circle_outlined,
              size: 14,
              color: selected ? Colors.white : AppColors.textSecondary,
            ),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: selected ? Colors.white : AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
