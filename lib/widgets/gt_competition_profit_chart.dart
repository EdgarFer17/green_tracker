import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../models/category_profit.dart';

class GTCompetitionProfitChart extends StatelessWidget {
  final List<CategoryProfit> data;

  const GTCompetitionProfitChart({
    super.key,
    required this.data,
  });

  String _shortName(String value) {
    if (value.length <= 12) {
      return value;
    }

    return '${value.substring(0, 10)}...';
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
          border: Border.all(
            color: AppColors.border,
          ),
        ),
        child: const Center(
          child: Text(
            'Ainda não existem resultados suficientes.',
            style: TextStyle(
              color: AppColors.subtitle,
            ),
          ),
        ),
      );
    }

    final visibleData = data.take(6).toList();

    final absoluteValues = visibleData
        .map((item) => item.profit.abs())
        .toList();

    var maxValue = absoluteValues.reduce(
      (a, b) => a > b ? a : b,
    );

    if (maxValue == 0) {
      maxValue = 10;
    }

    return Container(
      width: double.infinity,
      height: 300,
      padding: const EdgeInsets.fromLTRB(
        12,
        20,
        12,
        12,
      ),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.border,
        ),
      ),
      child: BarChart(
        BarChartData(
          minY: -maxValue * 1.20,
          maxY: maxValue * 1.20,
          alignment: BarChartAlignment.spaceAround,
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            getDrawingHorizontalLine: (value) {
              return FlLine(
                color: AppColors.border,
                strokeWidth: 1,
              );
            },
          ),
          borderData: FlBorderData(
            show: false,
          ),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(
              sideTitles: SideTitles(
                showTitles: false,
              ),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(
                showTitles: false,
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 45,
                getTitlesWidget: (value, meta) {
                  return Text(
                    'R\$ ${value.toStringAsFixed(0)}',
                    style: const TextStyle(
                      fontSize: 10,
                      color: AppColors.subtitle,
                    ),
                  );
                },
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 48,
                getTitlesWidget: (value, meta) {
                  final index = value.toInt();

                  if (index < 0 ||
                      index >= visibleData.length) {
                    return const SizedBox.shrink();
                  }

                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Transform.rotate(
                      angle: -0.45,
                      child: Text(
                        _shortName(
                          visibleData[index].name,
                        ),
                        style: const TextStyle(
                          fontSize: 10,
                          color: AppColors.subtitle,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          barTouchData: BarTouchData(
            touchTooltipData: BarTouchTooltipData(
              getTooltipItem: (
                group,
                groupIndex,
                rod,
                rodIndex,
              ) {
                final item = visibleData[group.x];

                return BarTooltipItem(
                  '${item.name}\n'
                  'R\$ ${item.profit.toStringAsFixed(2)}',
                  const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                );
              },
            ),
          ),
          barGroups: List.generate(
            visibleData.length,
            (index) {
              final item = visibleData[index];

              final color = item.profit >= 0
                  ? AppColors.green
                  : AppColors.red;

              return BarChartGroupData(
                x: index,
                barRods: [
                  BarChartRodData(
                    toY: item.profit,
                    width: 18,
                    color: color,
                    borderRadius: BorderRadius.vertical(
                      top: item.profit >= 0
                          ? const Radius.circular(6)
                          : Radius.zero,
                      bottom: item.profit < 0
                          ? const Radius.circular(6)
                          : Radius.zero,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}