import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../models/food_item.dart';
import '../../providers/meal_plan_provider.dart';
import '../../providers/notification_provider.dart';
import '../../providers/pantry_provider.dart';
import '../../providers/recipe_provider.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/common/buttons.dart';
import '../../widgets/common/food_item_card.dart';
import '../../widgets/common/layout.dart';
import '../../widgets/common/stat_chip.dart';
import '../../widgets/common/progress_bar.dart';
import '../../widgets/common/status_pill.dart';
import '../pantry/add_item_screen.dart';
import '../pantry/item_detail_screen.dart';
import '../recipes/generate_recipes_screen.dart';
import '../notifications/notifications_screen.dart';
import '../shopping/shopping_list_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final pantry = context.watch<PantryProvider>();
    final notif = context.watch<NotificationProvider>();
    final recipes = context.watch<RecipeProvider>();
    final meals = context.watch<MealPlanProvider>();
    final settings = context.watch<SettingsProvider>();
    final firstName = 'there';
    final expiringSoon = pantry.expiringWithin(settings.expiryWarnDays);
    final inStock = pantry.items.where((e) => e.inStock).take(5).toList();
    final outOfStock =
        pantry.items.where((e) => e.isOutOfStock).take(3).toList();
    final topMatch = recipes.topMatch;
    final cookable = recipes.cookableCount;
    final freshness = pantry.freshnessScore;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Stack(
          children: [
            CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                    child: _TopBar(notifCount: notif.unreadCount)),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      _Greeting(
                          name: firstName,
                          freshness: freshness,
                          inStock: pantry.inStockCount,
                          expiring: expiringSoon.length),
                      const SizedBox(height: 16),
                      _SyncCard(freshness: freshness, total: pantry.totalCount),
                      const SizedBox(height: 16),
                      _RecipeHero(
                        cookable: cookable,
                        topMatchTitle: topMatch?.recipe.title,
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                              builder: (_) => const GenerateRecipesScreen()),
                        ),
                      ),
                      const SizedBox(height: 20),
                      // 3-column stats row
                      Row(
                        children: [
                          Expanded(
                            child: StatChip(
                              value: '${pantry.inStockCount}',
                              label: 'In stock',
                              color: AppColors.successGreen,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: StatChip(
                              value: '${pantry.runningLowCount}',
                              label: 'Running low',
                              color: AppColors.warningOrange,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: StatChip(
                              value: '${pantry.outOfStockCount}',
                              label: 'Out of stock',
                              color: AppColors.dangerRed,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      SectionHeader(
                        title: 'Available in Fridge',
                        subtitle:
                            '${pantry.inStockCount} items tracked · ${meals.plannedForWeek(DateTime.now())} meals planned',
                        icon: Icons.kitchen_rounded,
                        actionLabel: 'See all',
                        onAction: () {},
                      ),
                      const SizedBox(height: 12),
                      if (inStock.isEmpty)
                        const EmptyState(
                          icon: Icons.inventory_2_outlined,
                          title: 'Your fridge is empty',
                          message:
                              'Add your first item to start tracking expiry and generating recipes.',
                        )
                      else
                        Column(
                          children: [
                            for (final item in inStock) ...[
                              FoodItemCard(
                                item: item,
                                onTap: () => _openDetail(context, item),
                                onUseToggled: (v) {
                                  if (v) {
                                    context
                                        .read<PantryProvider>()
                                        .markUsed(item.id);
                                  }
                                },
                              ),
                              const SizedBox(height: 10),
                            ],
                          ],
                        ),
                      const SizedBox(height: 20),
                      SectionHeader(
                        title: 'Restock Soon',
                        subtitle:
                            '${pantry.outOfStockCount} items need groceries',
                        icon: Icons.shopping_cart_checkout_rounded,
                        tileColor: AppColors.tilePeach,
                        iconColor: AppColors.terracotta,
                        actionLabel: 'List',
                        onAction: () => Navigator.of(context).push(
                          MaterialPageRoute(
                              builder: (_) => const ShoppingListScreen()),
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (outOfStock.isEmpty)
                        const EmptyState(
                          icon: Icons.check_circle_outline_rounded,
                          title: 'Nothing to restock',
                          message: 'Your pantry is fully stocked. Nice work!',
                        )
                      else
                        Column(
                          children: [
                            for (final item in outOfStock) ...[
                              _RestockCard(item: item),
                              const SizedBox(height: 10),
                            ],
                          ],
                        ),
                      const SizedBox(height: 16),
                    ]),
                  ),
                ),
              ],
            ),
            // Floating quick-scan pill
            Positioned(
              left: 0,
              right: 0,
              bottom: 16,
              child: Center(
                child: FloatingActionPill(
                  label: 'Quick Scan / Add Items',
                  icon: Icons.qr_code_scanner_rounded,
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const AddItemScreen()),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openDetail(BuildContext context, FoodItem item) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ItemDetailScreen(itemId: item.id)),
    );
  }
}

class _TopBar extends StatelessWidget {
  final int notifCount;
  const _TopBar({required this.notifCount});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: const BoxDecoration(
              color: AppColors.forestGreen,
              borderRadius: BorderRadius.all(Radius.circular(10)),
            ),
            child: const Icon(Icons.eco_rounded, color: Colors.white, size: 22),
          ),
          const SizedBox(width: 10),
          const Text(
            'FreshFlow',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppColors.forestGreen,
              letterSpacing: -0.2,
            ),
          ),
          const Spacer(),
          IconButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const NotificationsScreen()),
            ),
            icon: Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(Icons.notifications_none_rounded, size: 26),
                if (notifCount > 0)
                  Positioned(
                    right: -4,
                    top: -2,
                    child: CountBadge(count: notifCount, size: 16),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Greeting extends StatelessWidget {
  final String name;
  final int freshness;
  final int inStock;
  final int expiring;
  const _Greeting({
    required this.name,
    required this.freshness,
    required this.inStock,
    required this.expiring,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Good morning 👋',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Hi $name, let\'s keep your pantry fresh',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
              letterSpacing: -0.3,
            ),
          ),
        ],
      ),
    );
  }
}

class _SyncCard extends StatelessWidget {
  final int freshness;
  final int total;
  const _SyncCard({required this.freshness, required this.total});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE8EAE8), width: 0.8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: AppColors.successGreen,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                        color: AppColors.successGreen,
                        blurRadius: 6,
                        spreadRadius: 0),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'SMART FRIDGE SYNC ACTIVE',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                  letterSpacing: 0.6,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.mintGreen,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Icon(Icons.sensors_rounded,
                        size: 11, color: AppColors.successGreen),
                    SizedBox(width: 4),
                    Text(
                      'Live',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: AppColors.successGreen,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          FreshnessProgressBar(percent: freshness),
          const SizedBox(height: 12),
          Row(
            children: [
              Text(
                'Overall Freshness: $freshness%',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.successGreen,
                ),
              ),
              const Spacer(),
              Text(
                '$total items tracked',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RecipeHero extends StatelessWidget {
  final int cookable;
  final String? topMatchTitle;
  final VoidCallback onTap;
  const _RecipeHero({
    required this.cookable,
    required this.topMatchTitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: AppColors.heroGradient,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                  color: Colors.white.withValues(alpha: 0.25), width: 1),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: const [
                Icon(Icons.eco_rounded, size: 13, color: Colors.white),
                SizedBox(width: 5),
                Text(
                  'Zero Food Waste',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    letterSpacing: 0.8,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Text(
            cookable > 0
                ? '$cookable ${cookable == 1 ? 'recipe is' : 'recipes are'} ready to cook'
                : 'Generate recipes from your pantry',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              height: 1.2,
              letterSpacing: -0.2,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            topMatchTitle != null
                ? 'Top pick: $topMatchTitle'
                : 'We match what you have to cookable meals.',
            style: TextStyle(
              fontSize: 12.5,
              height: 1.45,
              color: Colors.white.withValues(alpha: 0.82),
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: onTap,
              icon: const Icon(Icons.bolt_rounded, size: 18),
              label: const Text(
                'Generate Recipes',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.terracotta,
                foregroundColor: Colors.white,
                elevation: 0,
                minimumSize: const Size.fromHeight(46),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RestockCard extends StatelessWidget {
  final FoodItem item;
  const _RestockCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.backgroundAlt,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE8EAE8), width: 0.8),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: item.category.tileColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(item.category.icon,
                color: item.category.iconColor, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                const StatusPill(
                  label: '0 left',
                  color: AppColors.dangerRed,
                  showDot: false,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const ShoppingListScreen()),
            ),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.cardWhite,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                    color: AppColors.terracotta.withValues(alpha: 0.3),
                    width: 1),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Icon(Icons.add_shopping_cart_rounded,
                      size: 14, color: AppColors.terracotta),
                  SizedBox(width: 4),
                  Text(
                    'Add',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.terracotta,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
