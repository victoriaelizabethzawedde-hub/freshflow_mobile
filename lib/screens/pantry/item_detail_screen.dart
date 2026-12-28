import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/date_utils.dart' as app_date;
import '../../models/freshness.dart';
import '../../providers/pantry_provider.dart';
import '../../providers/recipe_provider.dart';
import '../../widgets/common/app_header.dart';
import '../../widgets/common/layout.dart';
import '../../widgets/common/progress_bar.dart';
import '../../widgets/common/recipe_card.dart';
import '../../widgets/common/status_pill.dart';
import '../recipes/recipe_detail_screen.dart';

class ItemDetailScreen extends StatelessWidget {
  final String itemId;
  const ItemDetailScreen({super.key, required this.itemId});

  @override
  Widget build(BuildContext context) {
    final pantry = context.watch<PantryProvider>();
    final recipes = context.watch<RecipeProvider>();
    final item = pantry.findById(itemId);

    if (item == null) {
      return const Scaffold(
        body: EmptyState(
          icon: Icons.error_outline_rounded,
          title: 'Item not found',
        ),
      );
    }

    final fresh = item.freshness;
    final usingRecipes = recipes
        .rankedMatches()
        .where((m) => m.recipe.ingredients
            .any((ing) => ing.name.toLowerCase().contains(item.name.toLowerCase()) ||
                item.name.toLowerCase().contains(ing.name.toLowerCase())))
        .take(3)
        .toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            AppHeader(
              title: item.name,
              subtitle: '${item.quantityLabel} · ${item.category.name}',
              actions: [
                IconButton(
                  onPressed: () => _confirmDelete(context, pantry),
                  icon: const Icon(Icons.delete_outline_rounded,
                      color: AppColors.dangerRed),
                ),
              ],
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Hero card
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: AppColors.heroGradient,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 72,
                            height: 72,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Icon(item.category.icon,
                                color: Colors.white, size: 36),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  fresh.labelFor(item.daysLeft),
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Added ${app_date.AppDateUtils.shortDate(item.addedDate)} · Expires ${app_date.AppDateUtils.fullDate(item.expiryDate)}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color:
                                        Colors.white.withValues(alpha: 0.85),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          FreshnessRing(
                            percent: _freshnessRingPercent(fresh, item.daysLeft),
                            centerLabel: '${item.daysLeft}d',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    // Quantity controls
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.cardWhite,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                            color: const Color(0xFFE8EAE8), width: 0.8),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Quantity on hand',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textSecondary,
                              letterSpacing: 0.4,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              _QtyButton(
                                icon: Icons.remove_rounded,
                                onTap: () => pantry.adjustQuantity(
                                    item.id, -1),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                item.quantityLabel,
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(width: 12),
                              _QtyButton(
                                icon: Icons.add_rounded,
                                onTap: () => pantry.adjustQuantity(
                                    item.id, 1),
                              ),
                              const Spacer(),
                              if (item.inStock)
                                ElevatedButton.icon(
                                  onPressed: () => pantry.markUsed(item.id),
                                  icon: const Icon(Icons.check_rounded,
                                      size: 16),
                                  label: const Text('Mark used',
                                      style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700)),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.forestGreen,
                                    foregroundColor: Colors.white,
                                    elevation: 0,
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 14, vertical: 8),
                                    shape: RoundedRectangleBorder(
                                      borderRadius:
                                          BorderRadius.circular(999),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          FreshnessProgressBar(
                              percent: _freshnessRingPercent(
                                  fresh, item.daysLeft)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    // Status pills
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        if (item.inStock)
                          StatusPill(
                              label: fresh.shortLabel,
                              color: item.freshnessColor)
                        else
                          const StatusPill(
                              label: 'Out of stock',
                              color: AppColors.dangerRed),
                        if (item.isRunningLow && item.inStock)
                          const StatusPill(
                              label: 'Running low',
                              color: AppColors.warningOrange,
                              showDot: false),
                        if (item.price != null)
                          StatusPill(
                            label:
                                '\$${item.price!.toStringAsFixed(2)} paid',
                            color: AppColors.textSecondary,
                            showDot: false,
                          ),
                        if (item.barcode != null)
                          StatusPill(
                            label: 'Barcode ${item.barcode}',
                            color: AppColors.textSecondary,
                            showDot: false,
                          ),
                      ],
                    ),
                    if (item.notes != null) ...[
                      const SizedBox(height: 16),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.lightBlueTint,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.sticky_note_2_outlined,
                                size: 18, color: AppColors.textSecondary),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                item.notes!,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),
                    Text(
                      'Recipes using ${item.name}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (usingRecipes.isEmpty)
                      const EmptyState(
                        icon: Icons.restaurant_menu_outlined,
                        title: 'No matching recipes yet',
                        message:
                            'Add more ingredients to unlock recipes that use this item.',
                      )
                    else
                      Column(
                        children: [
                          for (final m in usingRecipes) ...[
                            RecipeMatchCard(
                              match: m,
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) =>
                                      RecipeDetailScreen(recipeId: m.recipe.id),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],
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

  int _freshnessRingPercent(FreshnessStatus status, int daysLeft) {
    switch (status) {
      case FreshnessStatus.fresh:
        return (60 + (daysLeft * 2)).clamp(0, 100);
      case FreshnessStatus.warning:
        return (daysLeft * 20).clamp(0, 100);
      case FreshnessStatus.critical:
        return 15;
      case FreshnessStatus.expired:
        return 0;
    }
  }

  void _confirmDelete(BuildContext context, PantryProvider pantry) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Remove item?'),
        content: const Text(
            'This will permanently remove the item from your pantry.'),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              pantry.deleteItem(itemId);
              Navigator.pop(ctx);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.dangerRed,
              foregroundColor: Colors.white,
              elevation: 0,
            ),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
  }
}

class _QtyButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _QtyButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppColors.inputFill,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 20, color: AppColors.textPrimary),
      ),
    );
  }
}
