import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/date_utils.dart' as app_date;
import '../../models/meal_plan.dart';
import '../../models/recipe.dart';
import '../../providers/meal_plan_provider.dart';
import '../../widgets/common/buttons.dart';
import '../../widgets/common/layout.dart';
import '../recipes/recipe_detail_screen.dart';
import '../recipes/recipes_screen.dart';

class MealPlanScreen extends StatefulWidget {
  const MealPlanScreen({super.key});

  @override
  State<MealPlanScreen> createState() => _MealPlanScreenState();
}

class _MealPlanScreenState extends State<MealPlanScreen> {
  late DateTime _weekStart;
  DateTime _selectedDay = DateTime.now();

  @override
  void initState() {
    super.initState();
    _weekStart = app_date.AppDateUtils.startOfWeek(DateTime.now());
  }

  void _changeWeek(int delta) {
    setState(() {
      _weekStart = _weekStart.add(Duration(days: delta * 7));
    });
  }

  @override
  Widget build(BuildContext context) {
    final plan = context.watch<MealPlanProvider>();
    final dayEntries = plan.forDay(_selectedDay);
    final weekEntries = plan.forWeek(_weekStart);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Meal Plan',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => _changeWeek(-1),
                    icon: const Icon(Icons.chevron_left_rounded),
                  ),
              Text(
                '${app_date.AppDateUtils.shortDate(_weekStart)} – ${app_date.AppDateUtils.shortDate(_weekStart.add(const Duration(days: 6)))}',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
                  IconButton(
                    onPressed: () => _changeWeek(1),
                    icon: const Icon(Icons.chevron_right_rounded),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            // Week strip
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: List.generate(7, (i) {
                  final d = _weekStart.add(Duration(days: i));
                  final isToday = app_date.AppDateUtils.isSameDay(d, DateTime.now());
                  final isSelected = app_date.AppDateUtils.isSameDay(d, _selectedDay);
                  final hasMeals = plan.forDay(d).isNotEmpty;
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedDay = d),
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.forestGreen
                              : AppColors.cardWhite,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isToday && !isSelected
                                ? AppColors.terracotta
                                : const Color(0xFFE8EAE8),
                            width: isToday && !isSelected ? 1.4 : 0.8,
                          ),
                        ),
                        child: Column(
                          children: [
                            Text(
                              ['M', 'T', 'W', 'T', 'F', 'S', 'S'][d.weekday - 1],
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: isSelected
                                    ? Colors.white70
                                    : AppColors.textMuted,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${d.day}',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: isSelected
                                    ? Colors.white
                                    : AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                color: hasMeals
                                    ? (isSelected
                                        ? Colors.white
                                        : AppColors.terracotta)
                                    : Colors.transparent,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: 16),
            // Day summary
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      app_date.AppDateUtils.isSameDay(_selectedDay, DateTime.now())
                          ? 'Today\'s meals'
                          : app_date.AppDateUtils.weekdayDate(_selectedDay),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  Text(
                    '${dayEntries.length} planned',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: dayEntries.isEmpty
                  ? EmptyState(
                      icon: Icons.event_busy_rounded,
                      title: 'No meals planned',
                      message:
                          'Pick a recipe and slot it into ${app_date.AppDateUtils.weekdayDate(_selectedDay)}.',
                      actionLabel: 'Browse recipes',
                      onAction: () => Navigator.of(context).push(
                        MaterialPageRoute(
                            builder: (_) => const RecipesScreen()),
                      ),
                    )
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                      children: [
                        for (final entry in dayEntries)
                          _MealEntryCard(
                            entry: entry,
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => RecipeDetailScreen(
                                    recipeId: entry.recipeId),
                              ),
                            ),
                            onCookedToggle: () =>
                                plan.toggleCooked(entry.id),
                            onRemove: () => plan.remove(entry.id),
                          ),
                      ],
                    ),
            ),
            // Weekly stats footer
            Container(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              decoration: const BoxDecoration(
                color: AppColors.cardWhite,
                border: Border(
                    top: BorderSide(color: Color(0xFFE8EAE8), width: 0.8)),
              ),
              child: Row(
                children: [
                  _Stat(
                    value: '${weekEntries.length}',
                    label: 'Planned this week',
                    color: AppColors.forestGreen,
                  ),
                  const SizedBox(width: 20),
                  _Stat(
                    value: '${plan.mealsCookedCount}',
                    label: 'Cooked',
                    color: AppColors.terracotta,
                  ),
                  const Spacer(),
                  PrimaryButton(
                    label: 'Add meal',
                    icon: Icons.add_rounded,
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                          builder: (_) => const RecipesScreen()),
                    ),
                    height: 44,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String value;
  final String label;
  final Color color;
  const _Stat({required this.value, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _MealEntryCard extends StatelessWidget {
  final MealEntry entry;
  final VoidCallback onTap;
  final VoidCallback onCookedToggle;
  final VoidCallback onRemove;
  const _MealEntryCard({
    required this.entry,
    required this.onTap,
    required this.onCookedToggle,
    required this.onRemove,
  });

  IconData get _icon => switch (entry.mealType) {
        MealType.breakfast => Icons.free_breakfast_rounded,
        MealType.lunch => Icons.lunch_dining_rounded,
        MealType.dinner => Icons.dinner_dining_rounded,
        MealType.snack => Icons.icecream_rounded,
      };

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE8EAE8), width: 0.8),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.tileMint,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(_icon, color: AppColors.forestGreen, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.mealType.label,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textSecondary,
                    letterSpacing: 0.4,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  entry.recipeTitle,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            children: [
              GestureDetector(
                onTap: onCookedToggle,
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: entry.cooked
                        ? AppColors.successGreen
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(7),
                    border: Border.all(
                      color: entry.cooked
                          ? AppColors.successGreen
                          : AppColors.inputBorder,
                      width: 1.4,
                    ),
                  ),
                  child: entry.cooked
                      ? const Icon(Icons.check_rounded,
                          size: 16, color: Colors.white)
                      : null,
                ),
              ),
              const SizedBox(height: 6),
              IconButton(
                onPressed: onRemove,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                icon: const Icon(Icons.close_rounded,
                    size: 16, color: AppColors.textMuted),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
