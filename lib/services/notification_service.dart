import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../core/constants/app_constants.dart';
import '../models/notification_item.dart';
import 'pantry_service.dart';
import 'storage_service.dart';

/// Schedules expiry / restock local notifications and keeps an in-app
/// notification centre backed by a JSON file.
class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final _plugin = FlutterLocalNotificationsPlugin();
  final _storage = StorageService.instance;
  final _pantry = PantryService.instance;

  List<AppNotification> _items = [];
  List<AppNotification> get items => List.unmodifiable(_items);

  bool _initialised = false;

  Future<void> init() async {
    if (_initialised) return;
    tz.initializeTimeZones();
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    const linuxInit = LinuxInitializationSettings(
      defaultActionName: 'Open notification',
    );
    const settings = InitializationSettings(
      android: androidInit,
      iOS: iosInit,
      linux: linuxInit,
    );
    await _plugin.initialize(
      settings,
      onDidReceiveNotificationResponse: _onTap,
    );
    final json = await _storage.readList(AppConstants.notificationsFile);
    _items = json.map(AppNotification.fromJson).toList();
    _initialised = true;
  }

  void Function(String? payload)? onTapRoute;

  void _onTap(NotificationResponse response) {
    if (onTapRoute != null) {
      onTapRoute!(response.payload);
    }
  }

  /// Requests the runtime POST_NOTIFICATIONS permission (Android 13+).
  Future<bool> requestPermissions() async {
    final ios = await _plugin
        .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(alert: true, badge: true, sound: true);
    final android = await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
    return ios ?? android ?? false;
  }

  // ── In-app centre ─────────────────────────────────────────────────────────

  Future<void> _persist() async {
    await _storage.writeList(
      AppConstants.notificationsFile,
      _items.map((e) => e.toJson()).toList(),
    );
  }

  Future<AppNotification> add({
    required NotificationType type,
    required String title,
    required String body,
    String? relatedItemId,
    bool broadcast = true,
  }) async {
    final n = AppNotification(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      type: type,
      title: title,
      body: body,
      createdAt: DateTime.now(),
      relatedItemId: relatedItemId,
    );
    _items = [n, ..._items];
    await _persist();
    if (broadcast) {
      await _showLocal(n);
    }
    return n;
  }

  Future<void> markRead(String id) async {
    _items =
        _items.map((e) => e.id == id ? e.copyWith(read: true) : e).toList();
    await _persist();
  }

  Future<void> markAllRead() async {
    _items = _items.map((e) => e.copyWith(read: true)).toList();
    await _persist();
  }

  Future<void> dismiss(String id) async {
    _items = _items.where((e) => e.id != id).toList();
    await _persist();
  }

  Future<void> clearAll() async {
    _items = [];
    await _persist();
  }

  int get unreadCount => _items.where((e) => !e.read).length;

  // ── Scheduling ────────────────────────────────────────────────────────────

  Future<void> _showLocal(AppNotification n) async {
    const androidDetails = AndroidNotificationDetails(
      'freshflow_expiry',
      'Expiry & restock alerts',
      channelDescription: 'Reminders when food is about to expire or run low.',
      importance: Importance.high,
      priority: Priority.high,
      color: Color(0xFF1B5E3B),
    );
    const iosDetails = DarwinNotificationDetails();
    const linuxDetails = LinuxNotificationDetails(
      defaultActionName: 'Open notification',
    );
    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
      linux: linuxDetails,
    );
    await _plugin.show(
      n.id.hashCode,
      n.title,
      n.body,
      details,
      payload: n.relatedItemId,
    );
  }

  /// Schedules a daily 9 AM check of the pantry that pushes notifications for
  /// items expiring within the configured warning window.
  Future<void> scheduleDailyExpiryCheck({int hour = 9}) async {
    final enabled =
        _storage.getBool(AppConstants.prefNotificationsEnabled, fallback: true);
    if (!enabled) return;
    // The Linux plugin does not implement zoned scheduling.
    if (!Platform.isLinux) {
      final warnDays = _storage.getInt(AppConstants.prefExpiryWarnDays,
          fallback: AppConstants.defaultExpiryWarnDays);
      final now = tz.TZDateTime.now(tz.local);
      var next = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour);
      if (next.isBefore(now)) {
        next = next.add(const Duration(days: 1));
      }
      await _plugin.zonedSchedule(
        1001,
        'FreshFlow freshness check',
        'Reviewing your pantry for expiring items…',
        next,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'freshflow_daily',
            'Daily freshness check',
            channelDescription: 'Daily review of expiring pantry items.',
            importance: Importance.defaultImportance,
          ),
          iOS: DarwinNotificationDetails(),
        ),
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
        payload: 'daily',
      );
      await _generateExpiryNotifications(warnDays: warnDays);
      return;
    }

    final warnDays = _storage.getInt(AppConstants.prefExpiryWarnDays,
        fallback: AppConstants.defaultExpiryWarnDays);
    // Generate the in-app notifications immediately so the centre reflects
    // today's state without waiting for the scheduled fire.
    await _generateExpiryNotifications(warnDays: warnDays);
  }

  /// Walks the pantry and creates in-app notifications for items expiring soon
  /// or already expired / out of stock. De-duplicates by item id + day.
  Future<void> _generateExpiryNotifications({required int warnDays}) async {
    final today = DateTime.now();
    final dayKey = '${today.year}-${today.month}-${today.day}';
    final existingKeys = _items
        .where((e) => e.relatedItemId != null)
        .map((e) => '${e.relatedItemId}-$dayKey')
        .toSet();

    for (final item in _pantry.items) {
      if (!item.inStock) continue;
      final key = '${item.id}-$dayKey';
      if (existingKeys.contains(key)) continue;
      final days = item.daysLeft;
      if (days < 0) {
        await add(
          type: NotificationType.expired,
          title: '${item.name} has expired',
          body: 'It expired ${-days} day(s) ago — consider removing it.',
          relatedItemId: item.id,
          broadcast: false,
        );
      } else if (days <= warnDays) {
        await add(
          type: NotificationType.expiryWarning,
          title: '${item.name} expires soon',
          body:
              'Use it within $days day(s). Tap for recipe ideas using this item.',
          relatedItemId: item.id,
          broadcast: false,
        );
      }
    }
    await _generateRestockNotifications(dayKey: dayKey);
  }

  Future<void> _generateRestockNotifications({required String dayKey}) async {
    for (final item in _pantry.items) {
      if (item.isOutOfStock) {
        final key = 'restock-${item.id}-$dayKey';
        if (_items.any((e) => e.relatedItemId == key)) continue;
        final n = AppNotification(
          id: 'restock-${item.id}-$dayKey',
          type: NotificationType.outOfStock,
          title: '${item.name} is out of stock',
          body: 'Add it to your shopping list to restock.',
          createdAt: DateTime.now(),
          relatedItemId: key,
        );
        _items = [n, ..._items];
      } else if (item.isRunningLow) {
        final key = 'low-${item.id}-$dayKey';
        if (_items.any((e) => e.relatedItemId == key)) continue;
        final n = AppNotification(
          id: 'low-${item.id}-$dayKey',
          type: NotificationType.runningLow,
          title: '${item.name} is running low',
          body:
              'Only ${item.quantity.toStringAsFixed(0)} ${item.unit.label} left.',
          createdAt: DateTime.now(),
          relatedItemId: key,
        );
        _items = [n, ..._items];
      }
    }
    await _persist();
  }

  /// Cancel every scheduled local notification (used when the user disables
  /// notifications in settings).
  Future<void> cancelAllScheduled() async {
    await _plugin.cancelAll();
  }
}
