import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../models/app_insight.dart';

class InsightCard extends StatelessWidget {
  final AppInsight insight;
  final VoidCallback? onTap;

  const InsightCard({
    super.key,
    required this.insight,
    this.onTap,
  });

  IconData get _icon {
    switch (insight.type) {
      case InsightType.success:
        return Icons.trending_up_rounded;
      case InsightType.warning:
        return Icons.warning_amber_rounded;
      case InsightType.info:
        return Icons.lightbulb_outline_rounded;
      case InsightType.achievement:
        return Icons.emoji_events_outlined;
    }
  }

  Color get _color {
    switch (insight.type) {
      case InsightType.success:
        return AppColors.green;
      case InsightType.warning:
        return Colors.orange;
      case InsightType.info:
        return AppColors.primary;
      case InsightType.achievement:
        return Colors.purple;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 12,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: const Color(0xFFE5E7EB),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: _color.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  _icon,
                  color: _color,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  insight.message,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.text,
                    fontSize: 13,
                    height: 1.35,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              if (onTap != null) ...[
                const SizedBox(width: 8),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.subtitle,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}