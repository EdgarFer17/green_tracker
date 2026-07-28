import 'package:flutter/material.dart';

import '../../../controllers/dashboard_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../../services/statistics_service.dart';
import '../../../widgets/gt_metric_card.dart';
import '../../../widgets/gt_section_title.dart';
import '../../../widgets/gt_category_profit_list.dart';

class StatisticsPage extends StatefulWidget {
  const StatisticsPage({super.key});

  @override
  State<StatisticsPage> createState() => _StatisticsPageState();
}

class _StatisticsPageState extends State<StatisticsPage> {
  late final DashboardController _controller;

  @override
  void initState() {
    super.initState();

    _controller = DashboardController();
    _controller.addListener(_refresh);
    _controller.loadBets();
  }

  void _refresh() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_refresh);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final stats = StatisticsService(_controller.bets);
    final competitionProfits = stats.profitByCompetition;
    final marketProfits = stats.profitByMarket;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Estatísticas',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: _controller.isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : RefreshIndicator(
              onRefresh: _controller.loadBets,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                children: [
                  const GTSectionTitle(
                    title: 'Resumo de desempenho',
                  ),
                  const SizedBox(height: 14),

                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.35,
                    children: [
                      GTMetricCard(
                        title: 'ROI',
                        value: '${stats.roi.toStringAsFixed(1)}%',
                        icon: Icons.trending_up_rounded,
                        iconColor: stats.roi >= 0
                            ? AppColors.green
                            : AppColors.red,
                        valueColor: stats.roi >= 0
                            ? AppColors.green
                            : AppColors.red,
                      ),
                      GTMetricCard(
                        title: 'Taxa de acerto',
                        value: '${stats.hitRate.toStringAsFixed(1)}%',
                        icon: Icons.track_changes_rounded,
                        iconColor: AppColors.primary,
                      ),
                      GTMetricCard(
                        title: 'Odd média',
                        value: stats.averageOdd.toStringAsFixed(2),
                        icon: Icons.show_chart_rounded,
                        iconColor: Colors.blue,
                      ),
                      GTMetricCard(
                        title: 'Stake média',
                        value:
                            'R\$ ${stats.averageStake.toStringAsFixed(2)}',
                        icon: Icons.payments_outlined,
                        iconColor: Colors.orange,
                      ),
                      GTMetricCard(
                        title: 'Total apostado',
                        value:
                            'R\$ ${stats.totalStake.toStringAsFixed(2)}',
                        icon: Icons.account_balance_wallet_outlined,
                        iconColor: Colors.purple,
                      ),
                      GTMetricCard(
                        title: 'Lucro total',
                        value:
                            'R\$ ${stats.totalProfit.toStringAsFixed(2)}',
                        icon: Icons.attach_money_rounded,
                        iconColor: stats.totalProfit >= 0
                            ? AppColors.green
                            : AppColors.red,
                        valueColor: stats.totalProfit >= 0
                            ? AppColors.green
                            : AppColors.red,
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  const GTSectionTitle(
                    title: 'Resultados',
                  ),
                  const SizedBox(height: 12),
                  const SizedBox(height: 24),

                    const GTSectionTitle(
                        title: 'Lucro por campeonato',
                      ),

                      const SizedBox(height: 12),

                      GTCategoryProfitList(
                        data: competitionProfits,
                      ),

                      const SizedBox(height: 24),

                      const GTSectionTitle(
                        title: 'Lucro por mercado',
                      ),

                      const SizedBox(height: 12),

                      GTCategoryProfitList(
                        data: marketProfits,
                      ),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppColors.border,
                      ),
                    ),
                    child: Column(
                      children: [
                        _ResultRow(
                          label: 'Greens',
                          value: '${stats.greens}',
                          color: AppColors.green,
                        ),
                        const Divider(),
                        _ResultRow(
                          label: 'Reds',
                          value: '${stats.reds}',
                          color: AppColors.red,
                        ),
                        const Divider(),
                        _ResultRow(
                          label: 'Pendentes',
                          value: '${stats.pending}',
                          color: Colors.grey,
                        ),
                        const Divider(),
                        _ResultRow(
                          label: 'Cashouts',
                          value: '${stats.cashouts}',
                          color: Colors.amber.shade800,
                        ),
                        const Divider(),
                        _ResultRow(
                          label: 'Canceladas',
                          value: '${stats.cancelled}',
                          color: Colors.blue,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class _ResultRow extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _ResultRow({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: AppColors.text,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }
}