import 'package:uuid/uuid.dart';

import '../core/constants/app_constants.dart';
import '../models/user_profile.dart';
import 'storage_service.dart';

/// Local-only auth for v1 (no remote backend). Persists the profile and a
/// logged-in flag in shared_preferences. The login screen validates email +
/// password shape; a real deployment would swap this for an API client.
class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  final _uuid = const Uuid();
  final _storage = StorageService.instance;

  UserProfile? _profile;
  UserProfile? get profile => _profile;
  bool get isLoggedIn => _storage.isLoggedIn && _profile != null;

  Future<void> load() async {
    final json = await _storage.readObject(AppConstants.profileFile);
    if (json != null) {
      _profile = UserProfile.fromJson(json);
    }
  }

  /// Validates and creates a new local account.
  Future<UserProfile> signUp({
    required String name,
    required String email,
    required String password,
    Set<String> dietaryPrefs = const {},
    int householdSize = AppConstants.defaultHouseholdSize,
  }) async {
    if (name.trim().isEmpty) throw AuthException('Please enter your name.');
    if (!_isValidEmail(email)) throw AuthException('Enter a valid email address.');
    if (password.length < 6) {
      throw AuthException('Password must be at least 6 characters.');
    }
    final profile = UserProfile(
      id: _uuid.v4(),
      name: name.trim(),
      email: email.trim(),
      dietaryPrefs: dietaryPrefs,
      householdSize: householdSize,
      joinedAt: DateTime.now(),
    );
    _profile = profile;
    await _storage.writeObject(AppConstants.profileFile, profile.toJson());
    await _storage.setLoggedIn(true);
    return profile;
  }

  /// Local sign-in: validates shape and re-uses the stored profile if present,
  /// otherwise creates a lightweight profile so the app is usable.
  Future<UserProfile> signIn({
    required String email,
    required String password,
  }) async {
    if (!_isValidEmail(email)) throw AuthException('Enter a valid email address.');
    if (password.isEmpty) throw AuthException('Please enter your password.');
    if (_profile == null) {
      // First local sign-in: build a profile from the provided email.
      final name = email.split('@').first;
      _profile = UserProfile(
        id: _uuid.v4(),
        name: name,
        email: email.trim(),
        joinedAt: DateTime.now(),
      );
      await _storage.writeObject(AppConstants.profileFile, _profile!.toJson());
    }
    await _storage.setLoggedIn(true);
    return _profile!;
  }

  Future<void> updateProfile(UserProfile profile) async {
    _profile = profile;
    await _storage.writeObject(AppConstants.profileFile, profile.toJson());
  }

  Future<void> signOut() async {
    await _storage.setLoggedIn(false);
  }

  bool _isValidEmail(String e) {
    final re = RegExp(r'^[\w.+-]+@[\w-]+\.[\w.-]+$');
    return re.hasMatch(e.trim());
  }
}

class AuthException implements Exception {
  final String message;
  AuthException(this.message);
  @override
  String toString() => message;
}
