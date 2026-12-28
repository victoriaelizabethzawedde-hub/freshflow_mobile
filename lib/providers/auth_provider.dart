import 'package:flutter/foundation.dart';

import '../models/user_profile.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final _service = AuthService.instance;

  UserProfile? get profile => _service.profile;
  bool get isLoggedIn => _service.isLoggedIn;

  Future<void> load() async {
    await _service.load();
    notifyListeners();
  }

  Future<void> signUp({
    required String name,
    required String email,
    required String password,
    Set<String> dietaryPrefs = const {},
    int householdSize = 2,
  }) async {
    await _service.signUp(
      name: name,
      email: email,
      password: password,
      dietaryPrefs: dietaryPrefs,
      householdSize: householdSize,
    );
    notifyListeners();
  }

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    await _service.signIn(email: email, password: password);
    notifyListeners();
  }

  Future<void> updateProfile(UserProfile profile) async {
    await _service.updateProfile(profile);
    notifyListeners();
  }

  Future<void> signOut() async {
    await _service.signOut();
    notifyListeners();
  }
}
