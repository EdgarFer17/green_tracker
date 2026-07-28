import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../models/bet_model.dart';
import '../models/bet_status.dart';

class GTDashboardInsights extends StatelessWidget {
  final List<BetModel> bets;

  const GTDashboardInsights({
    super.key,
    required this.bets,
  });

  List<BetModel> get _finishedBets {
    return bets.where((bet) {
      return bet.status != BetStatus.pending &&
          bet.status != BetStatus.cancelled;
    }).toList();
  }

  double get _biggestGreen {
    final profits = _finishedBets
        .map((bet) => bet.profit)
        .where((profit) => profit > 0)
        .toList();

    if (profits.isEmpty) {
      return 0;
    }

    return profits.reduce(
      (current, next) => current > next ? current : next,
    );
  }

  double get _biggestRed {
    final losses = _finishedBets
        .map((bet) => bet.profit)
        .where((profit) => profit < 0)
        .toList();

    if (losses.isEmpty) {
      return 0;
    }

    return losses.reduce(
      (current, next) => current < next ? current : next,
    );
  }

  String get _bestCompetition {
    final Map<String, double> profits = {};

    for (final bet in _finishedBets) {
      final competition = bet.competition.trim().isEmpty
          ? 'Sem campeonato'
          : bet.competition.trim();

      profits.update(
        competition,
        (value) => value + bet.profit,
        ifAbsent: () => bet.profit,
      );
    }

    if (profits.isEmpty) {
      return 'Sem dados';
    }

    final entries = profits.entries.toList()
      ..sort(
        (first, second) =>
            second.value.compareTo(first.value),
      );

    return entries.first.key;
  }

  String get _bestMarket {
    final Map<String, double> profits = {};

    for (final bet in _finishedBets) {
      final market = bet.market.trim().isEmpty
          ? 'Sem mercado'
          : bet.market.trim();

      profits.update(
        market,
        (value) => value + bet.profit,
        ifAbsent: () => bet.profit,
      );
    }

    if (profits.isEmpty) {
      return 'Sem dados';
    }

    final entries = profits.entries.toList()
      ..sort(
        (first, second) =>
            second.value.compareTo(first.value),
      );

    return entries.first.key;
  }

  String _formatMoney(double value) {
    return value.abs().toStringAsFixed(2).replaceAll('.', ',');
  }

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.20,
      children: [
        _InsightItem(
          title: 'Maior Green',
          value: _biggestGreen == 0
              ? 'Sem dados'
              : '+R\$ ${_formatMoney(_biggestGreen)}',
          icon: Icons.trending_up_rounded,
          color: AppColors.green,
        ),
        _InsightItem(
          title: 'Maior Red',
          value: _biggestRed == 0
              ? 'Sem dados'
              : '-R\$ ${_formatMoney(_biggestRed)}',
          icon: Icons.trending_down_rounded,
          color: AppColors.red,
        ),
        _InsightItem(
          title: 'Melhor campeonato',
          value: _bestCompetition,
          icon: Icons.emoji_events_outlined,
          color: Colors.orange,
        ),
        _InsightItem(
          title: 'Melhor mercado',
          value: _bestMarket,
          icon: Icons.analytics_outlined,
          color: AppColors.primary,
        ),
      ],
    );
  }
}

class _InsightItem extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _InsightItem({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.border,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(
              alpha: 0.025,
            ),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              size: 20,
              color: color,
            ),
          ),
          const Spacer(),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.subtitle,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            value,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 15,
              height: 1.15,
              color: color,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}