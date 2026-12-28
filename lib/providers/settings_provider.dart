import 'package:flutter/foundation.dart';

import '../core/constants/app_constants.dart';
import '../services/storage_service.dart';

/// App-level settings backed by shared_preferences, plus a re-export of the
/// active dietary preferences (used by the recipe engine).
class SettingsProvider extends ChangeNotifier {
  final _storage = StorageService.instance;

  bool _notificationsEnabled = true;
  int _expiryWarnDays = AppConstants.defaultExpiryWarnDays;
  bool _autoShoppingList = true;
  Set<String> _dietaryPrefs = {};
  int _householdSize = AppConstants.defaultHouseholdSize;
  bool _hasOnboarded = false;

  bool get notificationsEnabled => _notificationsEnabled;
  int get expiryWarnDays => _expiryWarnDays;
  bool get autoShoppingList => _autoShoppingList;
  Set<String> get dietaryPrefs => Set.unmodifiable(_dietaryPrefs);
  int get householdSize => _householdSize;
  bool get hasOnboarded => _hasOnboarded;

  Future<void> load() async {
    _notificationsEnabled =
        _storage.getBool(AppConstants.prefNotificationsEnabled, fallback: true);
    _expiryWarnDays = _storage.getInt(AppConstants.prefExpiryWarnDays,
        fallback: AppConstants.defaultExpiryWarnDays);
    _autoShoppingList = _storage.getBool(AppConstants.prefAutoShoppingList,
        fallback: true);
    _dietaryPrefs =
        _storage.getStringList(AppConstants.prefDietaryPrefs).toSet();
    _householdSize = _storage.getInt(AppConstants.prefHouseholdSize,
        fallback: AppConstants.defaultHouseholdSize);
    _hasOnboarded = _storage.hasOnboarded;
    notifyListeners();
  }

  Future<void> setNotificationsEnabled(bool value) async {
    _notificationsEnabled = value;
    await _storage.setBool(AppConstants.prefNotificationsEnabled, value);
    notifyListeners();
  }

  Future<void> setExpiryWarnDays(int value) async {
    _expiryWarnDays = value.clamp(1, 7);
    await _storage.setInt(AppConstants.prefExpiryWarnDays, _expiryWarnDays);
    notifyListeners();
  }

  Future<void> setAutoShoppingList(bool value) async {
    _autoShoppingList = value;
    await _storage.setBool(AppConstants.prefAutoShoppingList, value);
    notifyListeners();
  }

  Future<void> toggleDietaryPref(String id) async {
    if (_dietaryPrefs.contains(id)) {
      _dietaryPrefs = _dietaryPrefs.where((e) => e != id).toSet();
    } else {
      _dietaryPrefs = {..._dietaryPrefs, id};
    }
    await _storage.setStringList(
        AppConstants.prefDietaryPrefs, _dietaryPrefs.toList());
    notifyListeners();
  }

  Future<void> setHouseholdSize(int value) async {
    _householdSize = value.clamp(1, 12);
    await _storage.setInt(AppConstants.prefHouseholdSize, _householdSize);
    notifyListeners();
  }

  Future<void> markOnboarded() async {
    await _storage.markOnboarded();
    _hasOnboarded = true;
    notifyListeners();
  }
}
