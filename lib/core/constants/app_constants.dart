/// App-wide constants and tunable parameters.
class AppConstants {
  AppConstants._();

  static const String appName = 'FreshFlow';
  static const String appTagline = 'Zero food waste, every meal planned.';
  static const String appNameLong = 'FreshFlow — Smart Pantry OS';

  /// Data file names persisted by [StorageService].
  static const String pantryFile = 'pantry.json';
  static const String recipesFile = 'recipes.json';
  static const String mealPlanFile = 'meal_plan.json';
  static const String shoppingFile = 'shopping.json';
  static const String profileFile = 'profile.json';
  static const String notificationsFile = 'notifications.json';

  /// Shared-preferences keys.
  static const String prefOnboarded = 'onboarded';
  static const String prefLoggedIn = 'logged_in';
  static const String prefExpiryWarnDays = 'expiry_warn_days';
  static const String prefAutoShoppingList = 'auto_shopping_list';
  static const String prefNotificationsEnabled = 'notifications_enabled';
  static const String prefDietaryPrefs = 'dietary_prefs';
  static const String prefHouseholdSize = 'household_size';

  /// Freshness thresholds (days until expiry).
  static const int freshnessFreshDays = 4; // > 4 days
  static const int freshnessWarningDays = 1; // 1-4 days
  // <= 0 days = expired / critical

  /// Default notification lead time (days before expiry).
  static const int defaultExpiryWarnDays = 3;

  /// Default household size used for portion scaling.
  static const int defaultHouseholdSize = 2;
}

/// Dietary preference identifiers stored on the profile.
class DietaryPref {
  DietaryPref._();

  static const none = 'none';
  static const vegetarian = 'vegetarian';
  static const vegan = 'vegan';
  static const pescatarian = 'pescatarian';
  static const glutenFree = 'gluten_free';
  static const dairyFree = 'dairy_free';
  static const lowSodium = 'low_sodium';
  static const noPeanuts = 'no_peanuts';

  static const all = [
    vegetarian,
    vegan,
    pescatarian,
    glutenFree,
    dairyFree,
    lowSodium,
    noPeanuts,
  ];

  static String label(String id) {
    switch (id) {
      case vegetarian:
        return 'Vegetarian';
      case vegan:
        return 'Vegan';
      case pescatarian:
        return 'Pescatarian';
      case glutenFree:
        return 'Gluten Free';
      case dairyFree:
        return 'Dairy Free';
      case lowSodium:
        return 'Low Sodium';
      case noPeanuts:
        return 'No Peanuts';
      case none:
        return 'No Restrictions';
      default:
        return id;
    }
  }
}
