import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Segmented traffic-light progress bar used on the fridge-sync card. The
/// filled portion is green / amber / red depending on [percent] (0..100).
class FreshnessProgressBar extends StatelessWidget {
  final int percent;
  final double height;
  final bool showSegments;

  const FreshnessProgressBar({
    super.key,
    required this.percent,
    this.height = 8,
    this.showSegments = true,
  });

  Color _colorFor(int p) {
    if (p >= 60) return AppColors.freshnessHigh;
    if (p >= 30) return AppColors.freshnessMid;
    return AppColors.freshnessLow;
  }

  @override
  Widget build(BuildContext context) {
    final clamped = percent.clamp(0, 100);
    final color = _colorFor(clamped);
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        return SizedBox(
          height: height,
          child: Stack(
            children: [
              // Track
              Container(
                width: width,
                decoration: BoxDecoration(
                  color: const Color(0xFFD8E0EA),
                  borderRadius: BorderRadius.circular(height),
                ),
              ),
              // Filled portion
              FractionallySizedBox(
                widthFactor: clamped / 100,
                child: Container(
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(height),
                  ),
                ),
              ),
              if (showSegments)
                Row(
                  children: [
                    SizedBox(width: width * 0.6),
                    Container(width: 1, color: Colors.white.withValues(alpha: 0.6)),
                    SizedBox(width: width * 0.25),
                    Container(width: 1, color: Colors.white.withValues(alpha: 0.6)),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }
}

/// Thin circular freshness ring (used on detail screens).
class FreshnessRing extends StatelessWidget {
  final int percent;
  final double size;
  final double strokeWidth;
  final String? centerLabel;

  const FreshnessRing({
    super.key,
    required this.percent,
    this.size = 64,
    this.strokeWidth = 6,
    this.centerLabel,
  });

  @override
  Widget build(BuildContext context) {
    final clamped = percent.clamp(0, 100).toDouble();
    final color = clamped >= 60
        ? AppColors.freshnessHigh
        : clamped >= 30
            ? AppColors.freshnessMid
            : AppColors.freshnessLow;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CircularProgressIndicator(
            value: clamped / 100,
            strokeWidth: strokeWidth,
            backgroundColor: const Color(0xFFD8E0EA),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
          if (centerLabel != null)
            Text(
              centerLabel!,
              style: TextStyle(
                fontSize: size * 0.22,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
        ],
      ),
    );
  }
}
