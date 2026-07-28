import 'package:flutter/material.dart';
import '../../../widgets/gt_balance_card.dart';
import '../../bankroll/pages/bankroll_page.dart';
import '../../../controllers/dashboard_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/app_insight.dart';
import '../../../models/bet_model.dart';
import '../../../models/bet_status.dart';
import '../../../services/statistics_service.dart';
import '../../../widgets/gt_bet_card.dart';
import '../../../widgets/gt_button.dart';
import '../../../widgets/gt_drawer.dart';
import '../../../widgets/gt_metric_card.dart';
import '../../../widgets/insight_card.dart';
import '../../bets/pages/add_bet_page.dart';
import '../../../controllers/bankroll_controller.dart';
import '../../../services/bankroll_service.dart';
import '../../../widgets/gt_section_title.dart';
import '../../../widgets/gt_bankroll_chart.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  late final DashboardController _controller;
  late final BankrollController _bankrollController;

  @override
void initState() {
  super.initState();

  _controller = DashboardController();
  _bankrollController = BankrollController();

  _controller.addListener(_refreshDashboard);
  _bankrollController.addListener(_refreshDashboard);

  _loadDashboardData();
}

  Future<void> _loadDashboardData() async {
  await Future.wait([
    _controller.loadBets(),
    _bankrollController.loadMovements(),
  ]);
}

  void _refreshDashboard() {
    if (mounted) {
      setState(() {});
    }
  }

 @override
void dispose() {
  _controller.removeListener(_refreshDashboard);
  _bankrollController.removeListener(_refreshDashboard);

  _controller.dispose();
  _bankrollController.dispose();

  super.dispose();
}

  void _showMessage(
    String message, {
    bool isError = false,
  }) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppColors.red : AppColors.primary,
      ),
    );
  }

  void _showAllInsights(
    BuildContext context,
    List<AppInsight> insights,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      builder: (context) {
        return SafeArea(
          child: DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.65,
            minChildSize: 0.35,
            maxChildSize: 0.90,
            builder: (context, scrollController) {
              return Column(
                children: [
                  const SizedBox(height: 10),
                  Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.fromLTRB(20, 18, 20, 12),
                    child: Row(
                      children: [
                        Icon(
                          Icons.auto_awesome_outlined,
                          color: AppColors.primary,
                        ),
                        SizedBox(width: 10),
                        Text(
                          'Análises do seu histórico',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppColors.text,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView.separated(
                      controller: scrollController,
                      padding: const EdgeInsets.fromLTRB(
                        16,
                        0,
                        16,
                        24,
                      ),
                      itemCount: insights.length,
                      separatorBuilder: (_, __) {
                        return const SizedBox(height: 10);
                      },
                      itemBuilder: (context, index) {
                        return InsightCard(
                          insight: insights[index],
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }

  Future<void> _openAddBetPage() async {
    final newBet = await Navigator.push<BetModel>(
      context,
      MaterialPageRoute(
        builder: (context) => const AddBetPage(),
      ),
    );

    if (newBet == null) {
      return;
    }

    final saved = await _controller.addBet(newBet);

    if (!mounted) {
      return;
    }

    if (saved) {
      _showMessage('Aposta salva com sucesso.');
    } else {
      _showMessage(
        'Não foi possível salvar a aposta.',
        isError: true,
      );
    }
  }

  Future<void> _openEditBetPage(BetModel bet) async {
  final editedBet = await Navigator.push<BetModel>(
    context,
    MaterialPageRoute(
      builder: (context) => AddBetPage(
        betToEdit: bet,
      ),
    ),
  );

  if (editedBet == null) {
    return;
  }

  final updated = await _controller.updateBet(editedBet);

  if (!mounted) {
    return;
  }

  if (updated) {
    _showMessage('Aposta atualizada com sucesso.');
  } else {
    _showMessage(
      'Não foi possível atualizar a aposta.',
      isError: true,
    );
  }
}

  Future<void> _updateBetStatus(
    BetModel bet,
    BetStatus newStatus,
    double? cashoutValue,
  ) async {
    final updatedBet = bet.copyWith(
      status: newStatus,
      cashoutValue: cashoutValue,

      // Se deixou de ser Cashout, elimina o valor antigo.
      removeCashoutValue: newStatus != BetStatus.cashout,
    );

    final updated = await _controller.updateBet(updatedBet);

    if (!mounted) {
      return;
    }

    if (updated) {
      _showMessage('Status atualizado com sucesso.');
    } else {
      _showMessage(
        'Não foi possível atualizar a aposta.',
        isError: true,
      );
    }
  }

  @override
Widget build(BuildContext context) {
  final bets = _controller.bets;
  final insights = _controller.insights;
  final stats = StatisticsService(bets);

  final bankrollService = BankrollService(
    bets: bets,
    movements: _bankrollController.movements,
  );

  final totalProfit = bankrollService.bettingProfit;
  final currentBankroll = bankrollService.currentBankroll;

  return Scaffold(
      drawer: const GTDrawer(),
      appBar: AppBar(
  title: const Text(
    'Green Tracker',
    style: TextStyle(
      fontWeight: FontWeight.bold,
    ),
  ),
  actions: [
    IconButton(
      tooltip: 'Gestão de banca',
      icon: const Icon(
        Icons.account_balance_wallet_outlined,
      ),
      onPressed: () async {
  await Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => BankrollPage(
        bets: _controller.bets,
      ),
    ),
  );

  await _bankrollController.loadMovements();
},
    ),
  ],
),
      body: _controller.isLoading || _bankrollController.isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : RefreshIndicator(
              onRefresh: _loadDashboardData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GTBalanceCard(
                    currentBankroll: currentBankroll,
                    bettingProfit: totalProfit,
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => BankrollPage(
                            bets: _controller.bets,
                          ),
                        ),
                      );

                      await _bankrollController.loadMovements();
                    },
                  ),

                  const SizedBox(height: 16),
                  const SizedBox(height: 24),

                    const GTSectionTitle(
                      title: 'Evolução da banca',
                    ),

                    const SizedBox(height: 12),

                    GTBankrollChart(
                      bets: bets,
                      movements: _bankrollController.movements,
                    ),

                    const SizedBox(height: 24),
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 1.4,
                      children: [
                        GTMetricCard(
                          title: 'Banca Atual',
                          value:
                              'R\$ ${currentBankroll.toStringAsFixed(2)}',
                          icon: Icons.account_balance_wallet,
                          iconColor: Colors.blue,
                        ),
                        GTMetricCard(
                          title: 'Lucro Total',
                          value:
                              'R\$ ${totalProfit.toStringAsFixed(2)}',
                          icon: Icons.trending_up,
                          iconColor: totalProfit >= 0
                              ? AppColors.green
                              : AppColors.red,
                          valueColor: totalProfit >= 0
                              ? AppColors.green
                              : AppColors.red,
                        ),
                        GTMetricCard(
                          title: 'Greens',
                          value: '${stats.greens}',
                          icon: Icons.check_circle,
                          iconColor: AppColors.green,
                        ),
                        GTMetricCard(
                          title: 'Reds',
                          value: '${stats.reds}',
                          icon: Icons.cancel,
                          iconColor: AppColors.red,
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    if (insights.isNotEmpty) ...[
                      GTSectionTitle(
  title: "Insight do momento",
  actionText: "Ver todos",
  onAction: () {
    _showAllInsights(context, insights);
  },
),
                      const SizedBox(height: 6),
                      InsightCard(
                        insight: insights.first,
                        onTap: () {
                          _showAllInsights(
                            context,
                            insights,
                          );
                        },
                      ),
                      const SizedBox(height: 24),
                    ],

                    GTButton(
                      text: 'Nova Aposta',
                      icon: Icons.add,
                      onPressed: _openAddBetPage,
                    ),
                    const SizedBox(height: 28),

                   GTSectionTitle(
                    title: "Últimas Apostas",
                    actionText: "Ver todas",
                    onAction: () {},
                  ),

                    if (bets.isEmpty)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: AppColors.card,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Center(
                          child: Text(
                            'Nenhuma aposta cadastrada ainda.',
                            style: TextStyle(
                              color: AppColors.subtitle,
                            ),
                          ),
                        ),
                      )
                    else
                      ListView.builder(
                        shrinkWrap: true,
                        physics:
                            const NeverScrollableScrollPhysics(),
                        itemCount: bets.length,
                        itemBuilder: (context, index) {
                          final bet = bets[index];

                        return GTBetCard(
  bet: bet,
  onEdit: () {
    _openEditBetPage(bet);
  },
  onStatusChanged: (
    newStatus,
    cashoutValue,
  ) {
    _updateBetStatus(
      bet,
      newStatus,
      cashoutValue,
    );
  },
  onDelete: () async {
    final removed = await _controller.removeBet(bet.id);

    if (!mounted) {
      return;
    }

    if (removed) {
      _showMessage('Aposta excluída.');
    } else {
      _showMessage(
        'Não foi possível excluir a aposta.',
        isError: true,
      );
    }
  },
);
                        },
                      ),
                  ],
                ),
              ),
            ),
    );
  }
}