import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';

class GTPerformanceSummary extends StatelessWidget {
  final int greens;
  final int reds;
  final double hitRate;
  final double roi;

  const GTPerformanceSummary({
    super.key,
    required this.greens,
    required this.reds,
    required this.hitRate,
    required this.roi,
  });

  @override
  Widget build(BuildContext context) {
    final roiColor =
        roi >= 0 ? AppColors.green : AppColors.red;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.border,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: _PerformanceItem(
              icon: Icons.check_circle_rounded,
              title: 'Greens',
              value: '$greens',
              color: AppColors.green,
            ),
          ),
          _Divider(),
          Expanded(
            child: _PerformanceItem(
              icon: Icons.cancel_rounded,
              title: 'Reds',
              value: '$reds',
              color: AppColors.red,
            ),
          ),
          _Divider(),
          Expanded(
            child: _PerformanceItem(
              icon: Icons.track_changes_rounded,
              title: 'Acerto',
              value: '${hitRate.toStringAsFixed(0)}%',
              color: AppColors.primary,
            ),
          ),
          _Divider(),
          Expanded(
            child: _PerformanceItem(
              icon: roi >= 0
                  ? Icons.trending_up_rounded
                  : Icons.trending_down_rounded,
              title: 'ROI',
              value: '${roi.toStringAsFixed(1)}%',
              color: roiColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _PerformanceItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color color;

  const _PerformanceItem({
    required this.icon,
    required this.title,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(
            icon,
            size: 19,
            color: color,
          ),
        ),
        const SizedBox(height: 8),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ),
        const SizedBox(height: 3),
        Text(
          title,
          style: const TextStyle(
            fontSize: 11,
            color: AppColors.subtitle,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 62,
      margin: const EdgeInsets.symmetric(horizontal: 6),
      color: AppColors.border,
    );
  }
}