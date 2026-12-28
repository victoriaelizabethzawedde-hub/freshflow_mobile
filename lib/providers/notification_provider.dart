import 'package:flutter/foundation.dart';

import '../models/notification_item.dart';
import '../services/notification_service.dart';

class NotificationProvider extends ChangeNotifier {
  final _service = NotificationService.instance;

  List<AppNotification> get items => _service.items;
  int get unreadCount => _service.unreadCount;

  Future<void> init() async {
    await _service.init();
    notifyListeners();
  }

  Future<bool> requestPermissions() async {
    final ok = await _service.requestPermissions();
    notifyListeners();
    return ok;
  }

  Future<void> markRead(String id) async {
    await _service.markRead(id);
    notifyListeners();
  }

  Future<void> markAllRead() async {
    await _service.markAllRead();
    notifyListeners();
  }

  Future<void> dismiss(String id) async {
    await _service.dismiss(id);
    notifyListeners();
  }

  Future<void> clearAll() async {
    await _service.clearAll();
    notifyListeners();
  }

  Future<void> refreshFromPantry() async {
    await _service.scheduleDailyExpiryCheck();
    notifyListeners();
  }
}
