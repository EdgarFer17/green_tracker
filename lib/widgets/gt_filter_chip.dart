import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';

class GTFilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const GTFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
        backgroundColor: AppColors.card,
        selectedColor: AppColors.primary.withValues(alpha: 0.15),
        checkmarkColor: AppColors.primary,
        labelStyle: TextStyle(
          color: selected
              ? AppColors.primary
              : AppColors.text,
          fontWeight: FontWeight.w600,
        ),
        side: BorderSide(
          color: selected
              ? AppColors.primary
              : Colors.grey.shade300,
        ),
      ),
    );
  }
}