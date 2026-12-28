import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../models/shopping_item.dart';
import '../../providers/shopping_provider.dart';
import '../../widgets/common/app_header.dart';
import '../../widgets/common/buttons.dart';
import '../../widgets/common/layout.dart';
import '../../widgets/common/status_pill.dart';
import 'add_shopping_item_screen.dart';

class ShoppingListScreen extends StatefulWidget {
  const ShoppingListScreen({super.key});

  @override
  State<ShoppingListScreen> createState() => _ShoppingListScreenState();
}

class _ShoppingListScreenState extends State<ShoppingListScreen> {
  @override
  void initState() {
    super.initState();
    // Compile the smart list on first open so it reflects the live pantry.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ShoppingProvider>().compileSmart();
    });
  }

  @override
  Widget build(BuildContext context) {
    final shop = context.watch<ShoppingProvider>();
    final unchecked = shop.items.where((e) => !e.checked).toList();
    final checked = shop.items.where((e) => e.checked).toList();
    final autoItems =
        shop.items.where((e) => e.source != ShoppingSource.manual).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const AppHeader(
              title: 'Shopping List',
              subtitle: 'Auto-compiled from low stock, out-of-stock & planned meals.',
            ),
            // Smart summary card
            Container(
              margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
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
                          'SMART LIST',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: Colors.white70,
                            letterSpacing: 0.8,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${unchecked.length} items to buy',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${autoItems.length} auto · ${shop.items.length - autoItems.length} manual',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.white.withValues(alpha: 0.85),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    children: [
                      ElevatedButton.icon(
                        onPressed: () => shop.compileSmart(),
                        icon: const Icon(Icons.refresh_rounded, size: 16),
                        label: const Text('Recompile',
                            style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              Colors.white.withValues(alpha: 0.18),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (checked.isNotEmpty)
                        TextButton.icon(
                          onPressed: () => shop.clearChecked(),
                          icon: const Icon(Icons.delete_sweep_rounded,
                              size: 16, color: Colors.white70),
                          label: const Text('Clear done',
                              style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.white70)),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: shop.items.isEmpty
                  ? const EmptyState(
                      icon: Icons.shopping_cart_checkout_rounded,
                      title: 'Your list is empty',
                      message:
                          'Add items manually or recompile from your pantry.',
                    )
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                      children: [
                        if (unchecked.isNotEmpty) ...[
                          const _SectionLabel(label: 'To buy'),
                          for (final item in unchecked)
                            _ShoppingTile(
                              item: item,
                              onToggle: () => shop.toggleChecked(item.id),
                              onRemove: () => shop.remove(item.id),
                            ),
                        ],
                        if (checked.isNotEmpty) ...[
                          const SizedBox(height: 16),
                          const _SectionLabel(label: 'Done'),
                          for (final item in checked)
                            _ShoppingTile(
                              item: item,
                              onToggle: () => shop.toggleChecked(item.id),
                              onRemove: () => shop.remove(item.id),
                            ),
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
          label: 'Add item',
          icon: Icons.add_rounded,
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(
                builder: (_) => const AddShoppingItemScreen()),
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 4, 4, 10),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: AppColors.textSecondary,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}

class _ShoppingTile extends StatelessWidget {
  final ShoppingItem item;
  final VoidCallback onToggle;
  final VoidCallback onRemove;
  const _ShoppingTile({
    required this.item,
    required this.onToggle,
    required this.onRemove,
  });

  Color get _sourceColor => switch (item.source) {
        ShoppingSource.manual => AppColors.textSecondary,
        ShoppingSource.runningLow => AppColors.warningOrange,
        ShoppingSource.outOfStock => AppColors.dangerRed,
        ShoppingSource.recipeMissing => AppColors.terracotta,
        ShoppingSource.expiringSoon => AppColors.warningText,
      };

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE8EAE8), width: 0.8),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: onToggle,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: item.checked ? AppColors.forestGreen : Colors.transparent,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: item.checked
                      ? AppColors.forestGreen
                      : AppColors.inputBorder,
                  width: 1.4,
                ),
              ),
              child: item.checked
                  ? const Icon(Icons.check_rounded,
                      size: 16, color: Colors.white)
                  : null,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: item.checked
                        ? AppColors.textMuted
                        : AppColors.textPrimary,
                    decoration:
                        item.checked ? TextDecoration.lineThrough : null,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      '${item.quantity.toStringAsFixed(item.quantity == item.quantity.roundToDouble() ? 0 : 1)} ${item.unit}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    StatusPill(
                      label: item.source.label,
                      color: _sourceColor,
                      showDot: false,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 7, vertical: 2),
                    ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onRemove,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            icon: const Icon(Icons.close_rounded,
                size: 16, color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }
}
