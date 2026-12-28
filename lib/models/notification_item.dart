import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';

/// In-app notification type, mirroring the freshness + restock alerts.
enum NotificationType {
  expiryWarning,
  expired,
  runningLow,
  outOfStock,
  recipeReady,
  restockReminder,
  mealReminder;

  Color get accentColor {
    switch (this) {
      case NotificationType.expiryWarning:
      case NotificationType.runningLow:
        return AppColors.warningOrange;
      case NotificationType.expired:
      case NotificationType.outOfStock:
        return AppColors.dangerRed;
      case NotificationType.recipeReady:
      case NotificationType.mealReminder:
        return AppColors.forestGreen;
      case NotificationType.restockReminder:
        return AppColors.terracotta;
    }
  }

  IconData get icon {
    switch (this) {
      case NotificationType.expiryWarning:
      case NotificationType.expired:
        return Icons.schedule_rounded;
      case NotificationType.runningLow:
        return Icons.trending_down_rounded;
      case NotificationType.outOfStock:
        return Icons.remove_shopping_cart_rounded;
      case NotificationType.recipeReady:
        return Icons.restaurant_menu_rounded;
      case NotificationType.restockReminder:
        return Icons.shopping_cart_checkout_rounded;
      case NotificationType.mealReminder:
        return Icons.dinner_dining_rounded;
    }
  }

  static NotificationType fromString(String? s) {
    return NotificationType.values.firstWhere(
      (e) => e.name == s,
      orElse: () => NotificationType.expiryWarning,
    );
  }
}

/// A dismissible notification shown in the notifications centre and pushed
/// via [NotificationService].
class AppNotification {
  final String id;
  final NotificationType type;
  final String title;
  final String body;
  final DateTime createdAt;
  final bool read;
  final String? relatedItemId;

  AppNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.createdAt,
    this.read = false,
    this.relatedItemId,
  });

  AppNotification copyWith({
    String? id,
    NotificationType? type,
    String? title,
    String? body,
    DateTime? createdAt,
    bool? read,
    String? relatedItemId,
  }) {
    return AppNotification(
      id: id ?? this.id,
      type: type ?? this.type,
      title: title ?? this.title,
      body: body ?? this.body,
      createdAt: createdAt ?? this.createdAt,
      read: read ?? this.read,
      relatedItemId: relatedItemId ?? this.relatedItemId,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type.name,
        'title': title,
        'body': body,
        'createdAt': createdAt.toIso8601String(),
        'read': read,
        if (relatedItemId != null) 'relatedItemId': relatedItemId,
      };

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: json['id'] as String,
      type: NotificationType.fromString(json['type'] as String?),
      title: json['title'] as String,
      body: json['body'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      read: json['read'] as bool? ?? false,
      relatedItemId: json['relatedItemId'] as String?,
    );
  }
}
