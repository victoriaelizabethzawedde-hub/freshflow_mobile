import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/date_utils.dart' as app_date;
import '../../models/user_profile.dart';
import '../../providers/auth_provider.dart';
import '../../providers/meal_plan_provider.dart';
import '../../providers/pantry_provider.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/common/buttons.dart';
import 'edit_profile_screen.dart';
import 'settings_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final settings = context.watch<SettingsProvider>();
    final pantry = context.watch<PantryProvider>();
    final meals = context.watch<MealPlanProvider>();

    final profile = auth.profile;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Top bar
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Profile',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const SettingsScreen()),
                    ),
                    icon: const Icon(Icons.settings_rounded,
                        color: AppColors.textSecondary),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Avatar + name
              Center(
                child: Stack(
                  children: [
                    Container(
                      width: 92,
                      height: 92,
                      decoration: BoxDecoration(
                        color: AppColors.lightBlueTint,
                        shape: BoxShape.circle,
                        image: profile?.avatarPath != null
                            ? DecorationImage(
                                image: NetworkImage(profile!.avatarPath!),
                                fit: BoxFit.cover)
                            : null,
                      ),
                      child: profile?.avatarPath == null
                          ? const Icon(Icons.person_rounded,
                              size: 44, color: AppColors.textMuted)
                          : null,
                    ),
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: GestureDetector(
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                              builder: (_) => const EditProfileScreen()),
                        ),
                        child: Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: AppColors.terracotta,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2.5),
                          ),
                          child: const Icon(Icons.camera_alt_rounded,
                              size: 15, color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Center(
                child: Text(
                  profile?.name ?? 'FreshFlow User',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Center(
                child: Text(
                  profile?.email ?? '',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.mintGreen,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(Icons.verified_rounded,
                            size: 12, color: AppColors.successGreen),
                        SizedBox(width: 4),
                        Text(
                          'Verified',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: AppColors.successGreen,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Member since ${profile != null ? app_date.AppDateUtils.shortDate(profile.joinedAt) : '—'}',
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              // Stats strip
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
                decoration: BoxDecoration(
                  color: AppColors.lightBlueTint,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _StatBlock(
                        value: '${_wasteSaved(profile, pantry)}%',
                        label: 'Waste Saved',
                        color: AppColors.forestGreen,
                      ),
                    ),
                    Container(
                      width: 1,
                      height: 36,
                      color: const Color(0xFFD7DEE8),
                    ),
                    Expanded(
                      child: _StatBlock(
                        value: '${meals.mealsCookedCount}',
                        label: 'Meals Cooked',
                        color: AppColors.terracotta,
                        highlight: true,
                      ),
                    ),
                    Container(
                      width: 1,
                      height: 36,
                      color: const Color(0xFFD7DEE8),
                    ),
                    Expanded(
                      child: _StatBlock(
                        value: '${profile?.freshStreakDays ?? 0}d',
                        label: 'Fresh Streak',
                        color: AppColors.forestGreen,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              // Dietary preferences
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.cardWhite,
                  borderRadius: BorderRadius.circular(16),
                  border:
                      Border.all(color: const Color(0xFFE8EAE8), width: 0.8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: const [
                        Icon(Icons.restaurant_rounded,
                            size: 18, color: AppColors.forestGreen),
                        SizedBox(width: 8),
                        Text(
                          'Dietary Preferences',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        if (settings.dietaryPrefs.isEmpty)
                          const _DietChip(
                            label: 'No Restrictions',
                            color: AppColors.textSecondary,
                            selected: false,
                          )
                        else
                          for (final id in settings.dietaryPrefs)
                            _DietChip(
                              label: DietaryPref.label(id),
                              color: _dietColor(id),
                              selected: true,
                            ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Text(
                          'Household size',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const Spacer(),
                        _HouseholdStepper(),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              // Settings list
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.cardWhite,
                  borderRadius: BorderRadius.circular(16),
                  border:
                      Border.all(color: const Color(0xFFE8EAE8), width: 0.8),
                ),
                child: Column(
                  children: [
                    _SettingRow(
                      icon: Icons.person_outline_rounded,
                      label: 'Profile Details',
                      value: 'Edit name, email, photo',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                            builder: (_) => const EditProfileScreen()),
                      ),
                    ),
                    const _Divider(),
                    _SettingRow(
                      icon: Icons.sensors_rounded,
                      label: 'Paired Devices',
                      value: '${_pairedDevicesCount()} connected',
                      actionLabel: '+ Pair New',
                      onTap: () {},
                    ),
                    const _Divider(),
                    _SettingRow(
                      icon: Icons.tune_rounded,
                      label: 'Notification Rules',
                      value: '${settings.expiryWarnDays}d expiry warning',
                      actionLabel: 'Customize',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                            builder: (_) => const SettingsScreen()),
                      ),
                    ),
                    const _Divider(),
                    _SettingRow(
                      icon: Icons.auto_mode_rounded,
                      label: 'Auto Shopping List',
                      value: 'Compiled from low stock & planned meals',
                      trailing: _ToggleSwitch(
                        value: settings.autoShoppingList,
                        onChanged: (v) => settings.setAutoShoppingList(v),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              // Save button
              PrimaryButton(
                label: 'Save Changes',
                icon: Icons.save_rounded,
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Profile saved.'),
                      backgroundColor: AppColors.forestGreen,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),
              Center(
                child: TextButton.icon(
                  onPressed: () => _confirmSignOut(context, auth),
                  icon: const Icon(Icons.logout_rounded,
                      size: 16, color: AppColors.dangerRed),
                  label: const Text(
                    'Sign out',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.dangerRed,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  int _wasteSaved(UserProfile? profile, PantryProvider pantry) {
    // Derived: freshness score proxies waste-saved percentage.
    if (profile != null && profile.wasteSavedPercent > 0) {
      return profile.wasteSavedPercent;
    }
    return pantry.freshnessScore;
  }

  int _pairedDevicesCount() => 2;

  Color _dietColor(String id) {
    switch (id) {
      case DietaryPref.vegetarian:
      case DietaryPref.vegan:
        return AppColors.forestGreen;
      case DietaryPref.pescatarian:
        return const Color(0xFF1F5D7A);
      case DietaryPref.glutenFree:
        return const Color(0xFF6B4E9B);
      case DietaryPref.dairyFree:
        return AppColors.terracotta;
      case DietaryPref.lowSodium:
        return const Color(0xFF1F5D7A);
      case DietaryPref.noPeanuts:
        return AppColors.terracotta;
      default:
        return AppColors.textSecondary;
    }
  }

  void _confirmSignOut(BuildContext context, AuthProvider auth) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sign out?'),
        content:
            const Text('You\'ll need to sign back in to sync your pantry.'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              auth.signOut();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.dangerRed,
              foregroundColor: Colors.white,
              elevation: 0,
            ),
            child: const Text('Sign out'),
          ),
        ],
      ),
    );
  }
}

class _StatBlock extends StatelessWidget {
  final String value;
  final String label;
  final Color color;
  final bool highlight;
  const _StatBlock({
    required this.value,
    required this.label,
    required this.color,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    final content = Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
    if (!highlight) return content;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(12),
      ),
      child: content,
    );
  }
}

class _DietChip extends StatelessWidget {
  final String label;
  final Color color;
  final bool selected;
  const _DietChip(
      {required this.label, required this.color, required this.selected});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: selected ? color : AppColors.inputFill,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (selected)
            const Icon(Icons.check_rounded, size: 13, color: Colors.white)
          else
            Icon(Icons.circle_outlined, size: 12, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: selected ? Colors.white : AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _HouseholdStepper extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.inputFill,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            onPressed: () =>
                settings.setHouseholdSize(settings.householdSize - 1),
            icon: const Icon(Icons.remove_rounded, size: 16),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
          ),
          Text(
            '${settings.householdSize}',
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          IconButton(
            onPressed: () =>
                settings.setHouseholdSize(settings.householdSize + 1),
            icon: const Icon(Icons.add_rounded, size: 16),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
          ),
        ],
      ),
    );
  }
}

class _SettingRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final String? actionLabel;
  final VoidCallback? onTap;
  final Widget? trailing;
  const _SettingRow({
    required this.icon,
    required this.label,
    required this.value,
    this.actionLabel,
    this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.lightBlueTint,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 18, color: AppColors.textPrimary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                      letterSpacing: 0.3,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
            if (trailing != null)
              trailing!
            else if (actionLabel != null)
              Text(
                actionLabel!,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.terracotta,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(BuildContext context) =>
      const Divider(height: 1, color: Color(0xFFE8EAE8));
}

class _ToggleSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;
  const _ToggleSwitch({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Switch.adaptive(
      value: value,
      onChanged: onChanged,
      activeThumbColor: AppColors.forestGreen,
    );
  }
}
