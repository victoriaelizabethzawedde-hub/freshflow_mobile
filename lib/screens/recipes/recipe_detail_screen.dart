import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/date_utils.dart' as app_date;
import '../../models/recipe.dart';
import '../../providers/meal_plan_provider.dart';
import '../../providers/recipe_provider.dart';
import '../../widgets/common/app_header.dart';
import '../../widgets/common/buttons.dart';
import '../../widgets/common/layout.dart';
import '../../widgets/common/progress_bar.dart';
import '../../widgets/common/status_pill.dart';

class RecipeDetailScreen extends StatelessWidget {
  final String recipeId;
  const RecipeDetailScreen({super.key, required this.recipeId});

  @override
  Widget build(BuildContext context) {
    final recipes = context.watch<RecipeProvider>();
    final recipe = recipes.findById(recipeId);

    if (recipe == null) {
      return const Scaffold(
        body: EmptyState(
          icon: Icons.error_outline_rounded,
          title: 'Recipe not found',
        ),
      );
    }

    final match = recipes.match(recipe);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const AppHeader(title: 'Recipe'),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Header card
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        gradient: AppColors.heroGradient,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 6,
                            children: [
                              for (final mt in recipe.mealTypes)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    mt.label,
                                    style: const TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            recipe.title,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              height: 1.2,
                              letterSpacing: -0.3,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            recipe.description,
                            style: TextStyle(
                              fontSize: 13,
                              height: 1.5,
                              color: Colors.white.withValues(alpha: 0.88),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              _MetaChip(
                                  Icons.timer_rounded, '${recipe.minutes} min'),
                              const SizedBox(width: 10),
                              _MetaChip(Icons.restaurant_rounded,
                                  '${recipe.servings} servings'),
                              const SizedBox(width: 10),
                              _MetaChip(Icons.local_fire_department_rounded,
                                  recipe.difficulty),
                              const SizedBox(width: 10),
                              if (recipe.calories > 0)
                                _MetaChip(Icons.bolt_rounded,
                                    '${recipe.calories} kcal'),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    // Match summary
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.cardWhite,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                            color: const Color(0xFFE8EAE8), width: 0.8),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Pantry match',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textSecondary,
                                    letterSpacing: 0.4,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  match.matchLabel,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    color: match.canCook
                                        ? AppColors.successGreen
                                        : AppColors.terracotta,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          FreshnessRing(
                            percent: (match.matchFraction * 100).round(),
                            centerLabel:
                                '${(match.matchFraction * 100).round()}%',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    // Ingredients checklist
                    const Text(
                      'Ingredients',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.cardWhite,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                            color: const Color(0xFFE8EAE8), width: 0.8),
                      ),
                      child: Column(
                        children: recipe.ingredients.map((ing) {
                          final have = match.availableIngredients.any(
                              (n) => n.toLowerCase() == ing.name.toLowerCase());
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Row(
                              children: [
                                Container(
                                  width: 20,
                                  height: 20,
                                  decoration: BoxDecoration(
                                    color: have
                                        ? AppColors.successGreen
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(5),
                                    border: Border.all(
                                      color: have
                                          ? AppColors.successGreen
                                          : AppColors.inputBorder,
                                      width: 1.4,
                                    ),
                                  ),
                                  child: have
                                      ? const Icon(Icons.check_rounded,
                                          size: 14, color: Colors.white)
                                      : null,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    ing.name,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                                Text(
                                  '${ing.amount.toStringAsFixed(ing.amount == ing.amount.roundToDouble() ? 0 : 1)} ${ing.unit}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    if (match.missingIngredients.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final m in match.missingIngredients)
                            StatusPill(
                              label: m,
                              color: AppColors.warningText,
                              showDot: false,
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SecondaryButton(
                        label: 'Add missing to shopping list',
                        icon: Icons.add_shopping_cart_rounded,
                        onPressed: () {
                          final shop = context.read<MealPlanProvider>();
                          // Shopping additions handled in shopping screen via
                          // compile; show confirmation here.
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                  'Open the shopping list to auto-compile missing items.'),
                              backgroundColor: AppColors.forestGreen,
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                          shop; // reference to avoid lint
                        },
                      ),
                    ],
                    const SizedBox(height: 22),
                    // Steps
                    const Text(
                      'Steps',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.cardWhite,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                            color: const Color(0xFFE8EAE8), width: 0.8),
                      ),
                      child: Column(
                        children: List.generate(recipe.steps.length, (i) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 24,
                                  height: 24,
                                  decoration: const BoxDecoration(
                                    color: AppColors.forestGreen,
                                    shape: BoxShape.circle,
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    '${i + 1}',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    recipe.steps[i],
                                    style: const TextStyle(
                                      fontSize: 14,
                                      height: 1.5,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ),
                    ),
                    const SizedBox(height: 22),
                    Row(
                      children: [
                        Expanded(
                          child: PrimaryButton(
                            label: match.canCook ? 'Cook now' : 'Plan meal',
                            icon: match.canCook
                                ? Icons.restaurant_rounded
                                : Icons.event_rounded,
                            onPressed: () => _planMeal(context, recipe),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _planMeal(BuildContext context, Recipe recipe) async {
    final picked = await showModalBottomSheet<DateTime>(
      context: context,
      builder: (ctx) => _PlanSheet(initial: DateTime.now()),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
    );
    if (picked == null) return;
    if (!context.mounted) return;
    final type = await showModalBottomSheet<MealType>(
      context: context,
      builder: (ctx) => _MealTypeSheet(available: recipe.mealTypes),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
    );
    if (type == null) return;
    if (!context.mounted) return;
    await context.read<MealPlanProvider>().add(
          date: picked,
          mealType: type,
          recipeId: recipe.id,
          recipeTitle: recipe.title,
        );
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              '${recipe.title} planned for ${app_date.AppDateUtils.weekdayDate(picked)}.'),
          backgroundColor: AppColors.forestGreen,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }
}

class _MetaChip extends StatelessWidget {
  final IconData icon;
  final String text;
  const _MetaChip(this.icon, this.text);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12, color: Colors.white70),
        const SizedBox(width: 3),
        Text(
          text,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: Colors.white70,
          ),
        ),
      ],
    );
  }
}

class _PlanSheet extends StatelessWidget {
  final DateTime initial;
  const _PlanSheet({required this.initial});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 360,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Text(
                  'Choose a day',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: 14,
              itemBuilder: (ctx, i) {
                final d = initial.add(Duration(days: i));
                return ListTile(
                  leading: const Icon(Icons.event_rounded,
                      color: AppColors.forestGreen),
                  title: Text(i == 0
                      ? 'Today'
                      : i == 1
                          ? 'Tomorrow'
                          : app_date.AppDateUtils.weekdayDate(d)),
                  subtitle: Text(app_date.AppDateUtils.fullDate(d)),
                  onTap: () => Navigator.pop(context, d),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _MealTypeSheet extends StatelessWidget {
  final List<MealType> available;
  const _MealTypeSheet({required this.available});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 16, 0, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Which meal?',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          ...MealType.values.map((t) {
            final ok = available.contains(t);
            return ListTile(
              enabled: ok,
              leading: Icon(
                t == MealType.breakfast
                    ? Icons.free_breakfast_rounded
                    : t == MealType.lunch
                        ? Icons.lunch_dining_rounded
                        : t == MealType.dinner
                            ? Icons.dinner_dining_rounded
                            : Icons.icecream_rounded,
                color: ok ? AppColors.forestGreen : AppColors.textMuted,
              ),
              title: Text(t.label),
              onTap: ok ? () => Navigator.pop(context, t) : null,
            );
          }),
        ],
      ),
    );
  }
}
