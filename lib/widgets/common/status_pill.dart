import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Small rounded status pill with a leading dot, mirroring the "In Stock",
/// "Expires in 6d", "0 left" pills in the design.
class StatusPill extends StatelessWidget {
  final String label;
  final Color color;
  final Color? backgroundColor;
  final bool showDot;
  final IconData? icon;
  final EdgeInsets padding;

  const StatusPill({
    super.key,
    required this.label,
    required this.color,
    this.backgroundColor,
    this.showDot = true,
    this.icon,
    this.padding = const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
  });

  @override
  Widget build(BuildContext context) {
    final bg = backgroundColor ?? color.withValues(alpha: 0.12);
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: color),
            const SizedBox(width: 4),
          ] else if (showDot) ...[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.1,
            ),
          ),
        ],
      ),
    );
  }
}

/// Pre-styled pills for common statuses.
class FreshnessPill extends StatelessWidget {
  final String label;
  final Color color;
  const FreshnessPill({super.key, required this.label, required this.color});

  @override
  Widget build(BuildContext context) =>
      StatusPill(label: label, color: color);
}

/// Solid-colour chip used for dietary tags on the profile screen.
class SolidTag extends StatelessWidget {
  final String label;
  final Color color;
  const SolidTag({super.key, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// A small green checkbox-style "Use" toggle button.
class UseToggleButton extends StatelessWidget {
  final bool selected;
  final ValueChanged<bool>? onChanged;
  final String label;
  const UseToggleButton({
    super.key,
    this.selected = false,
    this.onChanged,
    this.label = 'Use',
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged?.call(!selected),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: selected ? AppColors.forestGreen : Colors.transparent,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: selected
                    ? AppColors.forestGreen
                    : AppColors.inputBorder,
                width: 1.4,
              ),
            ),
            child: selected
                ? const Icon(Icons.check_rounded,
                    size: 16, color: Colors.white)
                : null,
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: selected ? AppColors.forestGreen : AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}
