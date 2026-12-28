/// Source of a shopping-list entry: manually added or auto-compiled by the
/// smart engine (running-low / out-of-stock / recipe-missing).
enum ShoppingSource {
  manual,
  runningLow,
  outOfStock,
  recipeMissing,
  expiringSoon;

  String get label {
    switch (this) {
      case ShoppingSource.manual:
        return 'Manual';
      case ShoppingSource.runningLow:
        return 'Running low';
      case ShoppingSource.outOfStock:
        return 'Out of stock';
      case ShoppingSource.recipeMissing:
        return 'Recipe missing';
      case ShoppingSource.expiringSoon:
        return 'Replace soon';
    }
  }

  static ShoppingSource fromString(String? s) {
    return ShoppingSource.values.firstWhere(
      (e) => e.name == s,
      orElse: () => ShoppingSource.manual,
    );
  }
}

/// A single line on the smart shopping list.
class ShoppingItem {
  final String id;
  final String name;
  final double quantity;
  final String unit;
  final String? categoryId;
  final ShoppingSource source;
  final bool checked;
  final DateTime addedAt;
  final String? note;

  ShoppingItem({
    required this.id,
    required this.name,
    required this.quantity,
    required this.unit,
    this.categoryId,
    this.source = ShoppingSource.manual,
    this.checked = false,
    required this.addedAt,
    this.note,
  });

  ShoppingItem copyWith({
    String? id,
    String? name,
    double? quantity,
    String? unit,
    String? categoryId,
    ShoppingSource? source,
    bool? checked,
    DateTime? addedAt,
    String? note,
  }) {
    return ShoppingItem(
      id: id ?? this.id,
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      categoryId: categoryId ?? this.categoryId,
      source: source ?? this.source,
      checked: checked ?? this.checked,
      addedAt: addedAt ?? this.addedAt,
      note: note ?? this.note,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'quantity': quantity,
        'unit': unit,
        if (categoryId != null) 'categoryId': categoryId,
        'source': source.name,
        'checked': checked,
        'addedAt': addedAt.toIso8601String(),
        if (note != null) 'note': note,
      };

  factory ShoppingItem.fromJson(Map<String, dynamic> json) {
    return ShoppingItem(
      id: json['id'] as String,
      name: json['name'] as String,
      quantity: (json['quantity'] as num?)?.toDouble() ?? 1,
      unit: json['unit'] as String? ?? 'pcs',
      categoryId: json['categoryId'] as String?,
      source: ShoppingSource.fromString(json['source'] as String?),
      checked: json['checked'] as bool? ?? false,
      addedAt: DateTime.parse(json['addedAt'] as String),
      note: json['note'] as String?,
    );
  }
}
