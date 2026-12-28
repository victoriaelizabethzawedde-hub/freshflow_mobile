import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../providers/recipe_provider.dart';
import '../../providers/settings_provider.dart';
import '../../providers/shopping_provider.dart';
import '../../services/recipe_service.dart';
import '../../widgets/common/app_header.dart';
import '../../widgets/common/layout.dart';
import '../../widgets/common/recipe_card.dart';
import 'recipe_detail_screen.dart';

/// "Generate Recipes" — the AI-style matching screen. Lists recipes ranked by
/// how many of their ingredients are already in the pantry, lets the user
/// filter to "cook now" and bulk-add missing items to the shopping list.
class GenerateRecipesScreen extends StatefulWidget {
  const GenerateRecipesScreen({super.key});

  @override
  State<GenerateRecipesScreen> createState() => _GenerateRecipesScreenState();
}

class _GenerateRecipesScreenState extends State<GenerateRecipesScreen> {
  bool _cookOnly = false;
  bool _generating = true;
  List<RecipeMatch> _matches = [];

  @override
  void initState() {
    super.initState();
    // Simulate a brief "generation" step for the AI-matching animation.
    Future.microtask(() => _regenerate());
  }

  void _regenerate() {
    setState(() => _generating = true);
    Future.delayed(const Duration(milliseconds: 600), () {
      if (!mounted) return;
      final recipes = context.read<RecipeProvider>();
      final settings = context.read<SettingsProvider>();
      _matches = recipes.rankedMatches(
        dietaryPrefs: settings.dietaryPrefs,
        onlyCookable: _cookOnly,
      );
      setState(() => _generating = false);
    });
  }

  Future<void> _addMissingToShopping() async {
    final shop = context.read<ShoppingProvider>();
    await shop.compileSmart(plannedMatches: _matches);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              '${shop.autoCount} items auto-added to your shopping list.'),
          backgroundColor: AppColors.forestGreen,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final recipes = context.watch<RecipeProvider>();
    final cookable = recipes.cookableCount;
    final top = _matches.isNotEmpty ? _matches.first : null;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const AppHeader(
              title: 'Generate Recipes',
              subtitle: 'Matched live against your pantry.',
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Hero generation card
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        gradient: AppColors.heroGradient,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 5),
                                decoration: BoxDecoration(
                                  color:
                                      Colors.white.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: const [
                                    Icon(Icons.auto_awesome_rounded,
                                        size: 13, color: Colors.white),
                                    SizedBox(width: 5),
                                    Text(
                                      'AI MATCH',
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                        letterSpacing: 0.8,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Spacer(),
                              if (_generating)
                                const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor:
                                        AlwaysStoppedAnimation<Color>(
                                            Colors.white),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            _generating
                                ? 'Matching your pantry…'
                                : '$cookable ${cookable == 1 ? 'recipe is' : 'recipes are'} ready to cook',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              height: 1.2,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            top != null
                                ? 'Best pick: ${top.recipe.title}'
                                : 'We rank recipes by how many ingredients you already own.',
                            style: TextStyle(
                              fontSize: 12.5,
                              height: 1.45,
                              color:
                                  Colors.white.withValues(alpha: 0.85),
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: _generating ? null : _regenerate,
                                  icon: const Icon(Icons.refresh_rounded,
                                      size: 16),
                                  label: const Text('Regenerate',
                                      style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700)),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor:
                                        Colors.white.withValues(alpha: 0.18),
                                    foregroundColor: Colors.white,
                                    elevation: 0,
                                    minimumSize:
                                        const Size.fromHeight(42),
                                    shape: RoundedRectangleBorder(
                                      borderRadius:
                                          BorderRadius.circular(10),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: _addMissingToShopping,
                                  icon: const Icon(
                                      Icons.add_shopping_cart_rounded,
                                      size: 16),
                                  label: const Text('Add missing',
                                      style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700)),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.terracotta,
                                    foregroundColor: Colors.white,
                                    elevation: 0,
                                    minimumSize:
                                        const Size.fromHeight(42),
                                    shape: RoundedRectangleBorder(
                                      borderRadius:
                                          BorderRadius.circular(10),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        _ToggleChip(
                          label: 'Cookable now only',
                          selected: _cookOnly,
                          onTap: () {
                            setState(() => _cookOnly = !_cookOnly);
                            _regenerate();
                          },
                        ),
                        const Spacer(),
                        Text(
                          '${_matches.length} results',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    if (_generating)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 40),
                        child: Center(
                          child: CircularProgressIndicator(
                            color: AppColors.forestGreen,
                          ),
                        ),
                      )
                    else if (_matches.isEmpty)
                      const EmptyState(
                        icon: Icons.restaurant_menu_outlined,
                        title: 'No cookable recipes yet',
                        message:
                            'Add a few more pantry staples and tap Regenerate.',
                      )
                    else
                      Column(
                        children: [
                          for (final m in _matches) ...[
                            RecipeMatchCard(
                              match: m,
                              onPlan: () {},
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => RecipeDetailScreen(
                                      recipeId: m.recipe.id),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ToggleChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _ToggleChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? AppColors.forestGreen : AppColors.inputFill,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              selected ? Icons.check_circle_rounded : Icons.circle_outlined,
              size: 14,
              color: selected ? Colors.white : AppColors.textSecondary,
            ),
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
      ),
    );
  }
}
