import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/app_constants.dart';

/// Generic local persistence: JSON documents in the app's documents
/// directory plus typed settings in shared_preferences. No native DB needed,
/// so it works across Android / iOS / desktop without extra setup.
class StorageService {
  StorageService._();
  static final StorageService instance = StorageService._();

  late Directory _dir;
  late SharedPreferences _prefs;

  bool _ready = false;
  bool get isReady => _ready;

  Future<void> init() async {
    if (_ready) return;
    _dir = await getApplicationDocumentsDirectory();
    _prefs = await SharedPreferences.getInstance();
    _ready = true;
  }

  SharedPreferences get prefs => _prefs;

  // ── JSON documents ────────────────────────────────────────────────────────

  File _file(String name) => File(p.join(_dir.path, name));

  Future<List<Map<String, dynamic>>> readList(String fileName) async {
    if (!_ready) await init();
    final f = _file(fileName);
    if (!await f.exists()) return [];
    try {
      final raw = await f.readAsString();
      if (raw.trim().isEmpty) return [];
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded.cast<Map<String, dynamic>>();
      }
      return [];
    } catch (_) {
      return [];
    }
  }

  Future<void> writeList(String fileName, List<Map<String, dynamic>> data) async {
    if (!_ready) await init();
    final f = _file(fileName);
    final encoder = const JsonEncoder.withIndent('  ');
    await f.writeAsString(encoder.convert(data), flush: true);
  }

  Future<Map<String, dynamic>?> readObject(String fileName) async {
    if (!_ready) await init();
    final f = _file(fileName);
    if (!await f.exists()) return null;
    try {
      final raw = await f.readAsString();
      if (raw.trim().isEmpty) return null;
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) return decoded;
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<void> writeObject(String fileName, Map<String, dynamic> data) async {
    if (!_ready) await init();
    final f = _file(fileName);
    final encoder = const JsonEncoder.withIndent('  ');
    await f.writeAsString(encoder.convert(data), flush: true);
  }

  // ── Typed settings (shared_preferences) ───────────────────────────────────

  bool getBool(String key, {bool fallback = false}) =>
      _prefs.getBool(key) ?? fallback;

  Future<void> setBool(String key, bool value) => _prefs.setBool(key, value);

  int getInt(String key, {int fallback = 0}) =>
      _prefs.getInt(key) ?? fallback;

  Future<void> setInt(String key, int value) => _prefs.setInt(key, value);

  List<String> getStringList(String key, {List<String> fallback = const []}) =>
      _prefs.getStringList(key) ?? fallback;

  Future<void> setStringList(String key, List<String> value) =>
      _prefs.setStringList(key, value);

  // ── App-level booleans ────────────────────────────────────────────────────

  Future<void> markOnboarded() =>
      _prefs.setBool(AppConstants.prefOnboarded, true);

  bool get hasOnboarded => _prefs.getBool(AppConstants.prefOnboarded) ?? false;

  Future<void> setLoggedIn(bool value) =>
      _prefs.setBool(AppConstants.prefLoggedIn, value);

  bool get isLoggedIn => _prefs.getBool(AppConstants.prefLoggedIn) ?? false;

  Future<void> clearAll() async {
    await _prefs.clear();
    for (final name in [
      AppConstants.pantryFile,
      AppConstants.recipesFile,
      AppConstants.mealPlanFile,
      AppConstants.shoppingFile,
      AppConstants.profileFile,
      AppConstants.notificationsFile,
    ]) {
      final f = _file(name);
      if (await f.exists()) await f.delete();
    }
  }
}
