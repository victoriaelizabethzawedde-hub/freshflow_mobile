import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../models/category.dart';
import '../../models/food_item.dart';
import '../../models/freshness.dart';
import '../../providers/pantry_provider.dart';
import '../../widgets/common/buttons.dart';
import '../../widgets/common/category_chip.dart';
import '../../widgets/common/food_item_card.dart';
import '../../widgets/common/layout.dart';
import '../../widgets/common/stat_chip.dart';
import '../../widgets/common/status_pill.dart';
import 'add_item_screen.dart';
import 'item_detail_screen.dart';

class PantryScreen extends StatefulWidget {
  const PantryScreen({super.key});

  @override
  State<PantryScreen> createState() => _PantryScreenState();
}

class _PantryScreenState extends State<PantryScreen> {
  String _query = '';
  String? _category = 'all';
  int _filter = 0;

  static const _filters = ['Show All', 'In Stock', 'Low Stock', 'Out of Stock'];

  @override
  Widget build(BuildContext context) {
    final pantry = context.watch<PantryProvider>();

    List<FoodItem> visible = pantry.items;
    if (_category != null && _category != 'all') {
      visible = visible.where((e) => e.categoryId == _category).toList();
    }
    switch (_filter) {
      case 1:
        visible = visible.where((e) => e.inStock).toList();
        break;
      case 2:
        visible = visible.where((e) => e.isRunningLow).toList();
        break;
      case 3:
        visible = visible.where((e) => e.isOutOfStock).toList();
        break;
    }
    if (_query.isNotEmpty) {
      visible = visible
          .where((e) =>
              e.name.toLowerCase().contains(_query.toLowerCase()))
          .toList();
    }

    // Group by category
    final groups = <FoodCategory, List<FoodItem>>{};
    for (final item in visible) {
      groups.putIfAbsent(item.category, () => []).add(item);
    }
    final sortedGroups = groups.keys.toList()
      ..sort((a, b) {
        // sort groups by freshness urgency: groups with expiring items first
        final aUrgent = groups[a]!.any((e) =>
            e.freshness == FreshnessStatus.warning ||
            e.freshness == FreshnessStatus.critical ||
            e.freshness == FreshnessStatus.expired);
        final bUrgent = groups[b]!.any((e) =>
            e.freshness == FreshnessStatus.warning ||
            e.freshness == FreshnessStatus.critical ||
            e.freshness == FreshnessStatus.expired);
        if (aUrgent != bUrgent) return aUrgent ? -1 : 1;
        return a.name.compareTo(b.name);
      });

    final counts = <String, int>{};
    counts['all'] = pantry.items.length;
    for (final c in FoodCategory.all) {
      counts[c.id] = pantry.items.where((e) => e.categoryId == c.id).length;
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'My Pantry',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                          builder: (_) => const AddItemScreen()),
                    ),
                    icon: const Icon(Icons.add_circle_rounded,
                        size: 30, color: AppColors.forestGreen),
                  ),
                ],
              ),
            ),
            // Search bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.cardWhite,
                  borderRadius: BorderRadius.circular(14),
                  border:
                      Border.all(color: const Color(0xFFE8EAE8), width: 0.8),
                ),
                child: TextField(
                  onChanged: (v) => setState(() => _query = v),
                  decoration: InputDecoration(
                    hintText:
                        'Search ${pantry.totalCount} pantry items (e.g. tomato)',
                    hintStyle: const TextStyle(
                        fontSize: 13, color: AppColors.textMuted),
                    prefixIcon: const Icon(Icons.search_rounded,
                        size: 20, color: AppColors.textSecondary),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.mic_none_rounded,
                          size: 20, color: AppColors.textSecondary),
                      onPressed: () {},
                    ),
                    border: InputBorder.none,
                    contentPadding:
                        const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            // Status summary strip
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  _StatDot(
                      label: '${pantry.inStockCount} In Stock',
                      color: AppColors.successGreen),
                  const SizedBox(width: 14),
                  _StatDot(
                      label: '${pantry.expiringSoonCount} Expiring',
                      color: AppColors.warningOrange),
                  const SizedBox(width: 14),
                  _StatDot(
                      label: '${pantry.outOfStockCount} Depleted',
                      color: AppColors.textMuted),
                ],
              ),
            ),
            const SizedBox(height: 12),
            CategoryChipRow(
              selected: _category,
              onSelect: (id) => setState(() => _category = id),
              counts: counts,
            ),
            const SizedBox(height: 10),
            FilterTabRow(
              labels: _filters,
              selected: _filter,
              onSelect: (i) => setState(() => _filter = i),
            ),
            const SizedBox(height: 10),
            // List
            Expanded(
              child: visible.isEmpty
                  ? const EmptyState(
                      icon: Icons.inventory_2_outlined,
                      title: 'No items match',
                      message:
                          'Try a different category or filter, or add a new item.',
                    )
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                      children: [
                        for (final cat in sortedGroups) ...[
                          _GroupHeader(
                            category: cat,
                            items: groups[cat]!,
                          ),
                          const SizedBox(height: 10),
                          for (final item in groups[cat]!) ...[
                            FoodItemCard(
                              item: item,
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) =>
                                      ItemDetailScreen(itemId: item.id),
                                ),
                              ),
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
                          const SizedBox(height: 12),
                        ],
                      ],
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: FloatingActionPill(
          label: 'Add Item',
          icon: Icons.add_rounded,
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const AddItemScreen()),
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}

class _StatDot extends StatelessWidget {
  final String label;
  final Color color;
  const _StatDot({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _GroupHeader extends StatelessWidget {
  final FoodCategory category;
  final List<FoodItem> items;
  const _GroupHeader({required this.category, required this.items});

  @override
  Widget build(BuildContext context) {
    final expiring = items.where((e) =>
        e.freshness == FreshnessStatus.warning ||
        e.freshness == FreshnessStatus.critical).length;
    final outOfStock = items.where((e) => e.isOutOfStock).length;
    final fresh = items.where((e) =>
        e.freshness == FreshnessStatus.fresh && e.inStock).length;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE8EAE8), width: 0.8),
      ),
      child: Row(
        children: [
          IconTile(
            icon: category.icon,
            tileColor: category.tileColor,
            iconColor: category.iconColor,
            size: 40,
            iconSize: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  category.name,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${items.length} items registered · $fresh ready to cook',
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          if (outOfStock > 0)
            StatusPill(
              label: 'Need Grocery',
              color: AppColors.dangerRed,
              showDot: false,
            )
          else if (expiring > 0)
            StatusPill(
              label: '$expiring Urgent',
              color: AppColors.warningText,
              showDot: false,
            )
          else
            StatusPill(
              label: '$fresh Fresh',
              color: AppColors.successGreen,
              showDot: false,
            ),
        ],
      ),
    );
  }
}

