import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/services/bootstrap.dart';
import 'core/theme/app_theme.dart';
import 'providers/auth_provider.dart';
import 'providers/meal_plan_provider.dart';
import 'providers/notification_provider.dart';
import 'providers/pantry_provider.dart';
import 'providers/recipe_provider.dart';
import 'providers/settings_provider.dart';
import 'providers/shopping_provider.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/onboarding_screen.dart';
import 'screens/main_shell.dart';

/// Root widget: wires up all providers and chooses the initial screen based
/// on onboarding + auth state.
class FreshFlowApp extends StatelessWidget {
  const FreshFlowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
        ChangeNotifierProvider(create: (_) => PantryProvider()),
        ChangeNotifierProvider(create: (_) => RecipeProvider()),
        ChangeNotifierProvider(create: (_) => ShoppingProvider()),
        ChangeNotifierProvider(create: (_) => MealPlanProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
      ],
      child: MaterialApp(
        title: 'FreshFlow',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: ThemeMode.light,
        home: const _RootGate(),
      ),
    );
  }
}

/// Decides which screen to show while services bootstrap, then routes to
/// onboarding → login → main shell.
class _RootGate extends StatefulWidget {
  const _RootGate();

  @override
  State<_RootGate> createState() => _RootGateState();
}

class _RootGateState extends State<_RootGate> {
  bool _booted = false;

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    await Bootstrap.init(context);
    if (mounted) setState(() => _booted = true);
  }

  @override
  Widget build(BuildContext context) {
    if (!_booted) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFF1B5E3B)),
        ),
      );
    }
    final settings = context.watch<SettingsProvider>();
    final auth = context.watch<AuthProvider>();

    if (!settings.hasOnboarded) {
      return OnboardingScreen(
        onComplete: () => settings.markOnboarded(),
      );
    }
    if (!auth.isLoggedIn) {
      return const LoginScreen();
    }
    return const MainShell();
  }
}
