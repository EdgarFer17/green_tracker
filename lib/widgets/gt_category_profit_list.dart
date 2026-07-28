import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../models/category_profit.dart';

class GTCategoryProfitList extends StatelessWidget {
  final List<CategoryProfit> data;
  final int limit;

  const GTCategoryProfitList({
    super.key,
    required this.data,
    this.limit = 6,
  });

  String _formatMoney(double value) {
    return value.abs().toStringAsFixed(2).replaceAll('.', ',');
  }

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border),
        ),
        child: const Center(
          child: Text(
            'Ainda não existem resultados suficientes.',
            style: TextStyle(color: AppColors.subtitle),
          ),
        ),
      );
    }

    final visibleData = data.take(limit).toList();

    final highestAbsoluteProfit = visibleData
        .map((item) => item.profit.abs())
        .fold<double>(
          0,
          (current, value) => value > current ? value : current,
        );

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: List.generate(
          visibleData.length,
          (index) {
            final item = visibleData[index];
            final isPositive = item.profit >= 0;

            final color =
                isPositive ? AppColors.green : AppColors.red;

            final progress = highestAbsoluteProfit == 0
                ? 0.0
                : item.profit.abs() / highestAbsoluteProfit;

            return Padding(
              padding: EdgeInsets.only(
                bottom: index == visibleData.length - 1 ? 0 : 18,
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        width: 30,
                        height: 30,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.10),
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: Text(
                          '${index + 1}',
                          style: TextStyle(
                            color: color,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          item.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.text,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        '${isPositive ? '+' : '-'}'
                        'R\$ ${_formatMoney(item.profit)}',
                        style: TextStyle(
                          color: color,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 9),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 8,
                      backgroundColor:
                          AppColors.border.withValues(alpha: 0.55),
                      valueColor: AlwaysStoppedAnimation<Color>(color),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}