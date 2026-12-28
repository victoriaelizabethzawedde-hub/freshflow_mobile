import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Labeled text field with a leading icon and optional trailing widget,
/// matching the rounded blue-gray inputs in the design.
class AppTextField extends StatelessWidget {
  final String label;
  final String? hint;
  final IconData? icon;
  final Widget? trailing;
  final String? helper;
  final bool obscure;
  final TextInputType keyboardType;
  final TextEditingController? controller;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;
  final int maxLines;
  final bool enabled;

  const AppTextField({
    super.key,
    required this.label,
    this.hint,
    this.icon,
    this.trailing,
    this.helper,
    this.obscure = false,
    this.keyboardType = TextInputType.text,
    this.controller,
    this.validator,
    this.onChanged,
    this.maxLines = 1,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            if (helper != null)
              Text(
                helper!,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textMuted,
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          obscureText: obscure,
          keyboardType: keyboardType,
          validator: validator,
          onChanged: onChanged,
          maxLines: obscure ? 1 : maxLines,
          enabled: enabled,
          style: const TextStyle(
            fontSize: 15,
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w500,
          ),
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: icon != null
                ? Icon(icon, size: 20, color: AppColors.textSecondary)
                : null,
            suffixIcon: trailing,
          ),
        ),
      ],
    );
  }
}

/// A labelled field with a leading icon tile and trailing circular edit
/// button, used on the profile settings rows.
class ProfileFieldRow extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color tileColor;
  final Color iconColor;
  final VoidCallback? onTap;

  const ProfileFieldRow({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    this.tileColor = AppColors.lightBlueTint,
    this.iconColor = const Color(0xFF1F5D7A),
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: tileColor,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 18, color: iconColor),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                  letterSpacing: 0.4,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
        if (onTap != null)
          GestureDetector(
            onTap: onTap,
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: AppColors.lightBlueTint,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.edit_rounded,
                  size: 16, color: AppColors.textSecondary),
            ),
          ),
      ],
    );
  }
}
