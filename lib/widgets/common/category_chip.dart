import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../models/category.dart';

/// Horizontally-scrolling category chip row used above the pantry list.
class CategoryChipRow extends StatelessWidget {
  final String? selected;
  final ValueChanged<String> onSelect;
  final Map<String, int> counts;

  const CategoryChipRow({
    super.key,
    required this.selected,
    required this.onSelect,
    this.counts = const {},
  });

  @override
  Widget build(BuildContext context) {
    final chips = [
      const _ChipData(id: 'all', label: 'All Items', color: AppColors.forestGreen),
      ...FoodCategory.all.map((c) => _ChipData(id: c.id, label: c.name, color: c.iconColor)),
    ];
    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: chips.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final c = chips[i];
          final isActive = selected == c.id;
          final count = counts[c.id];
          return GestureDetector(
            onTap: () => onSelect(c.id),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: isActive ? c.color : AppColors.inputFill,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    c.label,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isActive ? Colors.white : AppColors.textPrimary,
                    ),
                  ),
                  if (count != null) ...[
                    const SizedBox(width: 6),
                    Text(
                      '($count)',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: isActive
                            ? Colors.white70
                            : AppColors.textMuted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ChipData {
  final String id;
  final String label;
  final Color color;
  const _ChipData({required this.id, required this.label, required this.color});
}

/// Filter tab row ("Show All / In Stock / Low Stock / Out of Stock").
class FilterTabRow extends StatelessWidget {
  final List<String> labels;
  final int selected;
  final ValueChanged<int> onSelect;

  const FilterTabRow({
    super.key,
    required this.labels,
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 34,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: labels.length,
        separatorBuilder: (_, __) => const SizedBox(width: 6),
        itemBuilder: (context, i) {
          final isActive = i == selected;
          return GestureDetector(
            onTap: () => onSelect(i),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: isActive
                    ? AppColors.forestGreen.withValues(alpha: 0.1)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isActive
                      ? AppColors.forestGreen.withValues(alpha: 0.3)
                      : Colors.transparent,
                ),
              ),
              child: Text(
                labels[i],
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isActive
                      ? AppColors.forestGreen
                      : AppColors.textSecondary,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
