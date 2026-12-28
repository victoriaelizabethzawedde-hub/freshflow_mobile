import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/date_utils.dart' as app_date;
import '../../models/food_item.dart';
import '../../models/freshness.dart';
import 'status_pill.dart';

/// Card representing a single in-stock pantry item: thumbnail / icon tile,
/// title, quantity, freshness pill and a "Use" checkbox.
class FoodItemCard extends StatelessWidget {
  final FoodItem item;
  final VoidCallback? onTap;
  final ValueChanged<bool>? onUseToggled;
  final bool showUseToggle;
  final Widget? trailing;

  const FoodItemCard({
    super.key,
    required this.item,
    this.onTap,
    this.onUseToggled,
    this.showUseToggle = true,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final fresh = item.freshness;
    final freshColor = item.freshnessColor;
    return Material(
      color: AppColors.cardWhite,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.cardWhite,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE8EAE8), width: 0.8),
          ),
          child: Row(
            children: [
              _Thumbnail(item: item),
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
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${item.quantityLabel} · added ${app_date.AppDateUtils.shortDate(item.addedDate)}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        if (item.inStock)
                          StatusPill(
                            label: fresh.shortLabel,
                            color: freshColor,
                          )
                        else if (item.isOutOfStock)
                          const StatusPill(
                            label: 'Out of stock',
                            color: AppColors.dangerRed,
                          ),
                        if (item.inStock && fresh != FreshnessStatus.expired)
                          StatusPill(
                            label: fresh == FreshnessStatus.critical
                                ? 'Expires today'
                                : 'Expires ${app_date.AppDateUtils.relativeDays(item.daysLeft)}',
                            color: freshColor,
                            backgroundColor: freshColor.withValues(alpha: 0.1),
                            showDot: false,
                          ),
                        if (item.isRunningLow && item.inStock)
                          const StatusPill(
                            label: 'Running low',
                            color: AppColors.warningOrange,
                            showDot: false,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              trailing ??
                  (showUseToggle && item.inStock
                      ? UseToggleButton(
                          selected: item.used,
                          onChanged: onUseToggled,
                        )
                      : const SizedBox(width: 24)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Compact horizontal variant used inside lists / sheets.
class FoodItemCardCompact extends StatelessWidget {
  final FoodItem item;
  final VoidCallback? onTap;
  final Widget? trailing;

  const FoodItemCardCompact({
    super.key,
    required this.item,
    this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.cardWhite,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColors.cardWhite,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE8EAE8), width: 0.8),
          ),
          child: Row(
            children: [
              _Thumbnail(item: item, size: 40),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  item.name,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
        ),
      ),
    );
  }
}

class _Thumbnail extends StatelessWidget {
  final FoodItem item;
  final double size;
  const _Thumbnail({required this.item, this.size = 52});

  @override
  Widget build(BuildContext context) {
    if (item.imagePath != null && item.imagePath!.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Image.network(
          item.imagePath!,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _iconTile(),
        ),
      );
    }
    return _iconTile();
  }

  Widget _iconTile() {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: item.category.tileColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(item.category.icon, color: item.category.iconColor, size: size * 0.5),
    );
  }
}
