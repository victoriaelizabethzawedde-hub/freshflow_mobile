import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../services/recipe_service.dart';
import 'buttons.dart';
import 'status_pill.dart';

/// Recipe match card: thumbnail, title, meta (time / servings / difficulty),
/// a match-percentage pill and a list of missing ingredients.
class RecipeMatchCard extends StatelessWidget {
  final RecipeMatch match;
  final VoidCallback? onTap;
  final VoidCallback? onPlan;

  const RecipeMatchCard({
    super.key,
    required this.match,
    this.onTap,
    this.onPlan,
  });

  @override
  Widget build(BuildContext context) {
    final recipe = match.recipe;
    final canCook = match.canCook;
    return Material(
      color: AppColors.cardWhite,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.cardWhite,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE8EAE8), width: 0.8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header strip with category icon + match pill
              Container(
                height: 84,
                decoration: BoxDecoration(
                  color: canCook
                      ? AppColors.forestGreen
                      : AppColors.forestGreen.withValues(alpha: 0.85),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(16),
                    topRight: Radius.circular(16),
                  ),
                ),
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            recipe.title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              height: 1.2,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 6,
                            children: [
                              _metaChip(Icons.timer_rounded,
                                  '${recipe.minutes}m'),
                              _metaChip(Icons.restaurant_rounded,
                                  '${recipe.servings} srv'),
                              _metaChip(Icons.local_fire_department_rounded,
                                  recipe.difficulty),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: canCook
                            ? AppColors.mintGreen
                            : Colors.white.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        match.matchLabel,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: canCook
                              ? AppColors.successGreen
                              : Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      recipe.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        height: 1.45,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        StatusPill(
                          label: '${match.availableCount} have',
                          color: AppColors.successGreen,
                          showDot: true,
                        ),
                        const SizedBox(width: 6),
                        StatusPill(
                          label: '${match.missingCount} missing',
                          color: match.missingCount == 0
                              ? AppColors.textMuted
                              : AppColors.warningText,
                          showDot: true,
                        ),
                      ],
                    ),
                    if (match.missingIngredients.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: match.missingIngredients
                            .take(5)
                            .map((name) => Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: AppColors.peach,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    name,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.warningText,
                                    ),
                                  ),
                                ))
                            .toList(),
                      ),
                    ],
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: PrimaryButton(
                            label: canCook ? 'Cook now' : 'View recipe',
                            icon: Icons.menu_book_rounded,
                            color: canCook
                                ? AppColors.terracotta
                                : AppColors.charcoal,
                            onPressed: onTap,
                            height: 44,
                          ),
                        ),
                        if (onPlan != null) ...[
                          const SizedBox(width: 8),
                          SizedBox(
                            height: 44,
                            child: OutlinedButton(
                              onPressed: onPlan,
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.forestGreen,
                                side: const BorderSide(
                                    color: AppColors.forestGreen, width: 1.2),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14),
                              ),
                              child: const Icon(Icons.event_rounded,
                                  size: 20),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _metaChip(IconData icon, String text) {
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
