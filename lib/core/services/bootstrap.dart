import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../providers/notification_provider.dart';
import '../../providers/pantry_provider.dart';
import '../../providers/settings_provider.dart';
import '../../services/meal_plan_service.dart';
import '../../services/notification_service.dart';
import '../../services/pantry_service.dart';
import '../../services/recipe_service.dart';
import '../../services/shopping_service.dart';
import '../../services/storage_service.dart';

/// Centralised startup: initialises storage + all singletons, then hydrates
/// every provider so the UI renders with real data on first frame.
class Bootstrap {
  Bootstrap._();

  static Future<void> init(BuildContext context) async {
    // 1. Storage
    await StorageService.instance.init();
    if (!context.mounted) return;

    // 2. Load settings + auth first (others depend on dietary prefs).
    final settings = context.read<SettingsProvider>();
    final auth = context.read<AuthProvider>();
    await settings.load();
    await auth.load();

    // 3. Domain data.
    await PantryService.instance.load();
    await RecipeService.instance.load();
    await ShoppingService.instance.load();
    await MealPlanService.instance.load();

    // 4. Notify the wrappers that their backing services are hydrated.
    if (context.mounted) {
      context.read<PantryProvider>(); // touched so the listener exists
    }

    // 5. Notifications — request permission lazily, but hydrate the centre
    //    and schedule the daily freshness check so alerts fire going forward.
    await NotificationService.instance.init();
    if (!context.mounted) return;
    if (settings.notificationsEnabled) {
      await NotificationService.instance.scheduleDailyExpiryCheck();
    }
    if (context.mounted) {
      context.read<NotificationProvider>(); // touch
    }
  }
}
