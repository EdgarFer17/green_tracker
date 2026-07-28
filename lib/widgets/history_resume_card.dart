import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';

class HistoryResumeCard extends StatelessWidget {
  final int total;
  final int greens;
  final double profit;

  const HistoryResumeCard({
    super.key,
    required this.total,
    required this.greens,
    required this.profit,
  });

  @override
  Widget build(BuildContext context) {
    final hitRate =
        total == 0 ? 0 : (greens / total * 100);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [

          _Item(
            title: 'Apostas',
            value: '$total',
          ),

          _Item(
            title: 'Green',
            value: '${hitRate.toStringAsFixed(0)}%',
            color: Colors.green,
          ),

          _Item(
            title: 'Lucro',
            value:
                'R\$ ${profit.toStringAsFixed(2)}',
            color: profit >= 0
                ? Colors.green
                : Colors.red,
          ),
        ],
      ),
    );
  }
}

class _Item extends StatelessWidget {
  final String title;
  final String value;
  final Color? color;

  const _Item({
    required this.title,
    required this.value,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [

        Text(
          title,
          style: const TextStyle(
            color: Colors.grey,
            fontSize: 13,
          ),
        ),

        const SizedBox(height: 6),

        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }
}