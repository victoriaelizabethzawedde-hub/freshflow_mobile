import 'package:flutter/material.dart';

/// FreshFlow brand palette, derived from the uploaded UI design.
///
/// The design pairs a deep **forest green** (eco / fresh / brand) with a warm
/// **terracotta orange** (high-contrast action colour), over a cool, near-white
/// blue-gray canvas. Status semantics are carried by green / amber / red.
class AppColors {
  AppColors._();

  // ── Brand ────────────────────────────────────────────────────────────────
  /// Deep forest green — primary brand colour (headers, toggles, success bg text).
  static const Color forestGreen = Color(0xFF1B5E3B);

  /// Slightly darker variant for pressed / emphasis states.
  static const Color forestGreenDark = Color(0xFF166534);

  /// Lighter forest green used for active chips.
  static const Color forestGreenChip = Color(0xFF1E6B45);

  /// Terracotta / rust orange — primary call-to-action colour.
  static const Color terracotta = Color(0xFFB5440E);

  /// Lighter terracotta for hovers / gradients.
  static const Color terracottaLight = Color(0xFFC14A10);

  // ── Surfaces ─────────────────────────────────────────────────────────────
  /// Page background — very light cool blue-gray.
  static const Color background = Color(0xFFF0F4F8);

  /// Slightly brighter background used in nested scrolls.
  static const Color backgroundAlt = Color(0xFFF7F8F9);

  /// Card surface.
  static const Color cardWhite = Color(0xFFFFFFFF);

  /// Input field fill (pale blue-gray).
  static const Color inputFill = Color(0xFFEDF2F7);

  /// Input / hairline border.
  static const Color inputBorder = Color(0xFFD7DEE8);

  /// Light blue tint used for stat strips and icon chips.
  static const Color lightBlueTint = Color(0xFFE7EEF6);

  /// Charcoal used for floating bottom pills.
  static const Color charcoal = Color(0xFF1E2521);

  // ── Status semantics ─────────────────────────────────────────────────────
  /// Mint / soft green background for "in stock" pills.
  static const Color mintGreen = Color(0xFFDCF3E4);

  /// Success / "fresh" text on mint.
  static const Color successGreen = Color(0xFF15803D);

  /// Peach background for warning pills.
  static const Color peach = Color(0xFFFDE8DD);

  /// Amber / "running low" accent.
  static const Color warningOrange = Color(0xFFE8871E);

  /// Strong warning text on peach.
  static const Color warningText = Color(0xFFC2410C);

  /// Danger red — expired / out of stock.
  static const Color dangerRed = Color(0xFFDC2626);

  /// Danger red background tint.
  static const Color dangerRedBg = Color(0xFFFDECEA);

  /// Out-of-stock soft red text.
  static const Color dangerText = Color(0xFFB22222);

  // ── Text ─────────────────────────────────────────────────────────────────
  /// Primary body text — near-black with a slight warm cast.
  static const Color textPrimary = Color(0xFF1A2B22);

  /// Secondary / caption text.
  static const Color textSecondary = Color(0xFF6B7280);

  /// Disabled / muted text.
  static const Color textMuted = Color(0xFF9CA3AF);

  // ── Icon tile tints ───────────────────────────────────────────────────────
  static const Color tileMint = Color(0xFFD9F2DC);
  static const Color tileBlue = Color(0xFFD6E9FA);
  static const Color tilePeach = Color(0xFFFBE0D2);
  static const Color tileLavender = Color(0xFFE7E0F5);
  static const Color tileRose = Color(0xFFFBE0E4);

  // ── Freshness traffic-light (used in progress bars) ──────────────────────
  static const Color freshnessHigh = Color(0xFF0E7A3C);
  static const Color freshnessMid = Color(0xFFF97350);
  static const Color freshnessLow = Color(0xFFDC2626);

  // ── Gradients ────────────────────────────────────────────────────────────
  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1F6B47), Color(0xFF15532F)],
  );
}
