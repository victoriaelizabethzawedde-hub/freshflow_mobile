import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import 'category.dart';
import 'freshness.dart';

/// Unit of measure for a pantry item.
enum QuantityUnit {
  pieces,
  grams,
  kilograms,
  milliliters,
  liters,
  packs,
  cans,
  bunches,
  slices;

  String get label {
    switch (this) {
      case QuantityUnit.pieces:
        return 'pcs';
      case QuantityUnit.grams:
        return 'g';
      case QuantityUnit.kilograms:
        return 'kg';
      case QuantityUnit.milliliters:
        return 'ml';
      case QuantityUnit.liters:
        return 'L';
      case QuantityUnit.packs:
        return 'packs';
      case QuantityUnit.cans:
        return 'cans';
      case QuantityUnit.bunches:
        return 'bunches';
      case QuantityUnit.slices:
        return 'slices';
    }
  }

  String display(double qty) {
    final s = qty == qty.roundToDouble()
        ? qty.toInt().toString()
        : qty.toStringAsFixed(1);
    return '$s $label';
  }

  static QuantityUnit fromString(String? s) {
    return QuantityUnit.values.firstWhere(
      (u) => u.name == s,
      orElse: () => QuantityUnit.pieces,
    );
  }
}

/// A single tracked food item in the user's fridge / pantry.
class FoodItem {
  final String id;
  final String name;
  final String categoryId;

  /// Stored quantity (number of pieces, grams, etc.).
  final double quantity;
  final QuantityUnit unit;

  /// When the item was added to the pantry.
  final DateTime addedDate;

  /// Best-before / expiry date.
  final DateTime expiryDate;

  /// Optional local asset path or network URL for the product photo.
  final String? imagePath;

  /// Optional stored barcode (from quick scan).
  final String? barcode;

  /// Optional price paid, used for waste-cost analytics.
  final double? price;

  /// Free-form notes (e.g. "opened", "store in door").
  final String? notes;

  /// Soft restock threshold: when quantity drops at or below this, the item
  /// is flagged as "running low" and added to the smart shopping list.
  final double restockThreshold;

  /// Whether the item has been marked as used / consumed.
  bool used;

  FoodItem({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.quantity,
    required this.unit,
    required this.addedDate,
    required this.expiryDate,
    this.imagePath,
    this.barcode,
    this.price,
    this.notes,
    this.restockThreshold = 1,
    this.used = false,
  });

  FoodCategory get category => FoodCategory.byId(categoryId);

  int get daysLeft =>
      expiryDate.difference(DateTime.now()).inDays;

  FreshnessStatus get freshness => computeFreshness(daysLeft);

  bool get isOutOfStock => quantity <= 0 && !used;

  bool get isRunningLow =>
      !isOutOfStock && quantity <= restockThreshold && !used;

  bool get inStock => quantity > 0 && !used;

  String get quantityLabel => unit.display(quantity);

  /// Freshness colour for pills / progress bars.
  Color get freshnessColor {
    switch (freshness) {
      case FreshnessStatus.fresh:
        return AppColors.successGreen;
      case FreshnessStatus.warning:
        return AppColors.warningOrange;
      case FreshnessStatus.critical:
        return AppColors.warningText;
      case FreshnessStatus.expired:
        return AppColors.dangerRed;
    }
  }

  FoodItem copyWith({
    String? id,
    String? name,
    String? categoryId,
    double? quantity,
    QuantityUnit? unit,
    DateTime? addedDate,
    DateTime? expiryDate,
    String? imagePath,
    String? barcode,
    double? price,
    String? notes,
    double? restockThreshold,
    bool? used,
  }) {
    return FoodItem(
      id: id ?? this.id,
      name: name ?? this.name,
      categoryId: categoryId ?? this.categoryId,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      addedDate: addedDate ?? this.addedDate,
      expiryDate: expiryDate ?? this.expiryDate,
      imagePath: imagePath ?? this.imagePath,
      barcode: barcode ?? this.barcode,
      price: price ?? this.price,
      notes: notes ?? this.notes,
      restockThreshold: restockThreshold ?? this.restockThreshold,
      used: used ?? this.used,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'categoryId': categoryId,
        'quantity': quantity,
        'unit': unit.name,
        'addedDate': addedDate.toIso8601String(),
        'expiryDate': expiryDate.toIso8601String(),
        if (imagePath != null) 'imagePath': imagePath,
        if (barcode != null) 'barcode': barcode,
        if (price != null) 'price': price,
        if (notes != null) 'notes': notes,
        'restockThreshold': restockThreshold,
        'used': used,
      };

  factory FoodItem.fromJson(Map<String, dynamic> json) {
    return FoodItem(
      id: json['id'] as String,
      name: json['name'] as String,
      categoryId: json['categoryId'] as String? ?? 'other',
      quantity: (json['quantity'] as num?)?.toDouble() ?? 0,
      unit: QuantityUnit.fromString(json['unit'] as String?),
      addedDate: DateTime.parse(json['addedDate'] as String),
      expiryDate: DateTime.parse(json['expiryDate'] as String),
      imagePath: json['imagePath'] as String?,
      barcode: json['barcode'] as String?,
      price: (json['price'] as num?)?.toDouble(),
      notes: json['notes'] as String?,
      restockThreshold:
          (json['restockThreshold'] as num?)?.toDouble() ?? 1,
      used: json['used'] as bool? ?? false,
    );
  }
}
