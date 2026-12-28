import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../core/theme/app_colors.dart';
import '../../models/category.dart';
import '../../models/food_item.dart';
import '../../providers/pantry_provider.dart';
import '../../widgets/common/app_header.dart';
import '../../widgets/common/buttons.dart';
import '../../widgets/common/text_fields.dart';

class AddItemScreen extends StatefulWidget {
  const AddItemScreen({super.key});

  @override
  State<AddItemScreen> createState() => _AddItemScreenState();
}

class _AddItemScreenState extends State<AddItemScreen> {
  final _name = TextEditingController();
  final _quantity = TextEditingController(text: '1');
  final _barcode = TextEditingController();
  final _price = TextEditingController();
  final _notes = TextEditingController();
  FoodCategory _category = FoodCategory.vegetables;
  QuantityUnit _unit = QuantityUnit.pieces;
  DateTime _expiry = DateTime.now().add(const Duration(days: 7));
  DateTime _added = DateTime.now();
  double _restockThreshold = 1;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _quantity.dispose();
    _barcode.dispose();
    _price.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _pickDate(bool isExpiry) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: isExpiry ? _expiry : _added,
      firstDate: isExpiry ? now : now.subtract(const Duration(days: 30)),
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        if (isExpiry) {
          _expiry = picked;
        } else {
          _added = picked;
        }
      });
    }
  }

  Future<void> _save() async {
    if (_name.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter an item name.'),
          backgroundColor: AppColors.dangerRed,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    setState(() => _saving = true);
    final item = FoodItem(
      id: const Uuid().v4(),
      name: _name.text.trim(),
      categoryId: _category.id,
      quantity: double.tryParse(_quantity.text) ?? 1,
      unit: _unit,
      addedDate: _added,
      expiryDate: _expiry,
      barcode: _barcode.text.trim().isEmpty ? null : _barcode.text.trim(),
      price: double.tryParse(_price.text),
      notes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
      restockThreshold: _restockThreshold,
    );
    await context.read<PantryProvider>().addItem(item);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${item.name} added to your pantry.'),
          backgroundColor: AppColors.forestGreen,
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.pop(context, true);
    }
    if (mounted) setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const AppHeader(
              title: 'Add Pantry Item',
              subtitle: 'Scan or enter the details of what you\'re stocking.',
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Quick actions row
                    Row(
                      children: [
                        Expanded(
                          child: _QuickAction(
                            icon: Icons.qr_code_scanner_rounded,
                            label: 'Scan barcode',
                            color: AppColors.forestGreen,
                            onTap: () {},
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _QuickAction(
                            icon: Icons.photo_camera_rounded,
                            label: 'Take photo',
                            color: AppColors.terracotta,
                            onTap: () {},
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    AppTextField(
                      label: 'Item Name',
                      hint: 'e.g. Cherry Tomatoes',
                      icon: Icons.label_outline_rounded,
                      controller: _name,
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
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(c.icon,
                                    size: 14,
                                    color: selected
                                        ? Colors.white
                                        : c.iconColor),
                                const SizedBox(width: 5),
                                Text(
                                  c.name,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: selected
                                        ? Colors.white
                                        : AppColors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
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
                            controller: _quantity,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 2,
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
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12),
                                decoration: BoxDecoration(
                                  color: AppColors.inputFill,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<QuantityUnit>(
                                    value: _unit,
                                    isExpanded: true,
                                    items: QuantityUnit.values
                                        .map((u) => DropdownMenuItem(
                                              value: u,
                                              child: Text(u.label),
                                            ))
                                        .toList(),
                                    onChanged: (v) => setState(
                                        () => _unit = v ?? _unit),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _DateField(
                            label: 'Added',
                            value:
                                '${_added.day}/${_added.month}/${_added.year}',
                            onTap: () => _pickDate(false),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _DateField(
                            label: 'Expires',
                            value:
                                '${_expiry.day}/${_expiry.month}/${_expiry.year}',
                            onTap: () => _pickDate(true),
                            accent: AppColors.terracotta,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      label: 'Barcode (optional)',
                      hint: 'Scan or type',
                      icon: Icons.qr_code_rounded,
                      controller: _barcode,
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      label: 'Price (optional)',
                      hint: '0.00',
                      icon: Icons.attach_money_rounded,
                      keyboardType: TextInputType.number,
                      controller: _price,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: AppTextField(
                            label: 'Restock threshold',
                            hint: 'When to alert low stock',
                            icon: Icons.warning_amber_rounded,
                            keyboardType: TextInputType.number,
                            controller: TextEditingController(
                                text: _restockThreshold.toStringAsFixed(0)),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(' '),
                              const SizedBox(height: 8),
                              _Stepper(
                                value: _restockThreshold,
                                onChanged: (v) => setState(
                                    () => _restockThreshold = v),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      label: 'Notes (optional)',
                      hint: 'e.g. opened, store in door',
                      icon: Icons.notes_rounded,
                      controller: _notes,
                      maxLines: 2,
                    ),
                    const SizedBox(height: 22),
                    PrimaryButton(
                      label: 'Add to Pantry',
                      icon: Icons.check_rounded,
                      loading: _saving,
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

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 64,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
              color: color.withValues(alpha: 0.25), width: 1),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DateField extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback onTap;
  final Color accent;
  const _DateField({
    required this.label,
    required this.value,
    required this.onTap,
    this.accent = AppColors.forestGreen,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            height: 50,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: AppColors.inputFill,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(Icons.calendar_today_rounded,
                    size: 18, color: accent),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    value,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                const Icon(Icons.chevron_right_rounded,
                    size: 18, color: AppColors.textMuted),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Stepper extends StatelessWidget {
  final double value;
  final ValueChanged<double> onChanged;
  const _Stepper({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 50,
      decoration: BoxDecoration(
        color: AppColors.inputFill,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            onPressed: () => onChanged((value - 1).clamp(0, 20).toDouble()),
            icon: const Icon(Icons.remove_rounded, size: 18),
          ),
          Text(
            value.toStringAsFixed(0),
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          IconButton(
            onPressed: () => onChanged((value + 1).clamp(0, 20).toDouble()),
            icon: const Icon(Icons.add_rounded, size: 18),
          ),
        ],
      ),
    );
  }
}
