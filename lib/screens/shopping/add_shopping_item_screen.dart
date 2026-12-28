import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../models/category.dart';
import '../../providers/shopping_provider.dart';
import '../../widgets/common/app_header.dart';
import '../../widgets/common/buttons.dart';
import '../../widgets/common/text_fields.dart';

class AddShoppingItemScreen extends StatefulWidget {
  const AddShoppingItemScreen({super.key});

  @override
  State<AddShoppingItemScreen> createState() => _AddShoppingItemScreenState();
}

class _AddShoppingItemScreenState extends State<AddShoppingItemScreen> {
  final _name = TextEditingController();
  final _qty = TextEditingController(text: '1');
  final _note = TextEditingController();
  FoodCategory _category = FoodCategory.other;
  String _unit = 'pcs';

  @override
  void dispose() {
    _name.dispose();
    _qty.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_name.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter an item name.'),
          backgroundColor: AppColors.dangerRed,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    await context.read<ShoppingProvider>().addManual(
          name: _name.text.trim(),
          quantity: double.tryParse(_qty.text) ?? 1,
          unit: _unit,
          categoryId: _category.id,
          note: _note.text.trim().isEmpty ? null : _note.text.trim(),
        );
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const AppHeader(title: 'Add to Shopping List'),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppTextField(
                      label: 'Item Name',
                      hint: 'e.g. Oat milk',
                      icon: Icons.label_outline_rounded,
                      controller: _name,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: AppTextField(
                            label: 'Quantity',
                            icon: Icons.numbers_rounded,
                            keyboardType: TextInputType.number,
                            controller: _qty,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Unit',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Container(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 12),
                                decoration: BoxDecoration(
                                  color: AppColors.inputFill,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<String>(
                                    value: _unit,
                                    isExpanded: true,
                                    items: const [
                                      DropdownMenuItem(
                                          value: 'pcs', child: Text('pcs')),
                                      DropdownMenuItem(
                                          value: 'packs', child: Text('packs')),
                                      DropdownMenuItem(
                                          value: 'grams', child: Text('grams')),
                                      DropdownMenuItem(
                                          value: 'liters',
                                          child: Text('liters')),
                                    ],
                                    onChanged: (v) =>
                                        setState(() => _unit = v ?? 'pcs'),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Category',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: FoodCategory.all.map((c) {
                        final selected = c.id == _category.id;
                        return GestureDetector(
                          onTap: () => setState(() => _category = c),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: selected
                                  ? c.iconColor
                                  : AppColors.inputFill,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              c.name,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: selected
                                    ? Colors.white
                                    : AppColors.textPrimary,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      label: 'Note (optional)',
                      hint: 'e.g. low-sugar version',
                      icon: Icons.notes_rounded,
                      controller: _note,
                      maxLines: 2,
                    ),
                    const SizedBox(height: 22),
                    PrimaryButton(
                      label: 'Add to List',
                      icon: Icons.add_shopping_cart_rounded,
                      onPressed: _save,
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
