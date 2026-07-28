import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../models/bankroll_movement.dart';
import '../models/bet_model.dart';

class GTBankrollChart extends StatelessWidget {
  final List<BetModel> bets;
  final List<BankrollMovement> movements;

  const GTBankrollChart({
    super.key,
    required this.bets,
    required this.movements,
  });

  List<FlSpot> _buildSpots() {
    final events = <_BankrollEvent>[];

    for (final movement in movements) {
      events.add(
        _BankrollEvent(
          date: movement.date,
          amount: movement.signedAmount,
        ),
      );
    }

    for (final bet in bets) {
      if (bet.status.name == 'pending') {
        continue;
      }

      events.add(
        _BankrollEvent(
          date: bet.date,
          amount: bet.profit,
        ),
      );
    }

    events.sort(
      (a, b) => a.date.compareTo(b.date),
    );

    final spots = <FlSpot>[
      const FlSpot(0, 0),
    ];

    var balance = 0.0;

    for (var index = 0; index < events.length; index++) {
      balance += events[index].amount;

      spots.add(
        FlSpot(
          (index + 1).toDouble(),
          balance,
        ),
      );
    }

    return spots;
  }

  @override
  Widget build(BuildContext context) {
    final spots = _buildSpots();

    final values = spots.map((spot) => spot.y).toList();

    var minimumValue = values.reduce(
      (a, b) => a < b ? a : b,
    );

    var maximumValue = values.reduce(
      (a, b) => a > b ? a : b,
    );

    if (minimumValue == maximumValue) {
      minimumValue -= 10;
      maximumValue += 10;
    }

    final verticalPadding =
        (maximumValue - minimumValue).abs() * 0.15;

    return Container(
      width: double.infinity,
      height: 240,
      padding: const EdgeInsets.fromLTRB(
        16,
        20,
        16,
        12,
      ),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.border,
        ),
      ),
      child: LineChart(
        LineChartData(
          minX: 0,
          maxX: (spots.length - 1).toDouble(),
          minY: minimumValue - verticalPadding,
          maxY: maximumValue + verticalPadding,
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: _calculateInterval(
              minimumValue,
              maximumValue,
            ),
            getDrawingHorizontalLine: (value) {
              return FlLine(
                color: AppColors.border,
                strokeWidth: 1,
              );
            },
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
            bottomTitles: const AxisTitles(
              sideTitles: SideTitles(
                showTitles: false,
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 52,
                getTitlesWidget: (value, meta) {
                  return Text(
                    'R\$ ${value.toStringAsFixed(0)}',
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.subtitle,
                    ),
                  );
                },
              ),
            ),
          ),
          borderData: FlBorderData(
            show: false,
          ),
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              getTooltipItems: (spots) {
                return spots.map((spot) {
                  return LineTooltipItem(
                    'R\$ ${spot.y.toStringAsFixed(2)}',
                    const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  );
                }).toList();
              },
            ),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              curveSmoothness: 0.25,
              color: AppColors.primary,
              barWidth: 3,
              isStrokeCapRound: true,
              dotData: FlDotData(
                show: spots.length <= 12,
              ),
              belowBarData: BarAreaData(
                show: true,
                color: AppColors.primary.withValues(
                  alpha: 0.12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  double _calculateInterval(
    double minimum,
    double maximum,
  ) {
    final difference = (maximum - minimum).abs();

    if (difference <= 20) {
      return 5;
    }

    if (difference <= 100) {
      return 20;
    }

    if (difference <= 500) {
      return 100;
    }

    return 250;
  }
}

class _BankrollEvent {
  final DateTime date;
  final double amount;

  const _BankrollEvent({
    required this.date,
    required this.amount,
  });
}