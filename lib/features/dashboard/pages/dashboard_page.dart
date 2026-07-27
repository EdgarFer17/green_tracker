import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/bet_model.dart';
import '../../../models/bet_status.dart';
import '../../../widgets/gt_button.dart';
import '../../../widgets/gt_drawer.dart';
import '../../../widgets/gt_metric_card.dart';
import '../../../widgets/gt_bet_card.dart';
import '../../bets/pages/add_bet_page.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final List<BetModel> _bets = [];
  double _bankroll = 10.0; // Banca inicial R$ 10,00

  // Cálculo de Lucro Total
  double get _totalProfit {
    return _bets.fold(0.0, (sum, bet) => sum + bet.profit);
  }

  // Contagem de Greens
  int get _greenCount {
    return _bets.where((b) => b.status == BetStatus.green).length;
  }

  // Contagem de Reds
  int get _redCount {
    return _bets.where((b) => b.status == BetStatus.red).length;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const GTDrawer(),
      appBar: AppBar(
        title: const Text(
          "Green Tracker",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Grid de Métricas Dinâmico
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.4,
              children: [
                GTMetricCard(
                  title: "Banca Atual",
                  value: "R\$ ${(_bankroll + _totalProfit).toStringAsFixed(2)}",
                  icon: Icons.account_balance_wallet,
                  iconColor: Colors.blue,
                ),
                GTMetricCard(
                  title: "Lucro Total",
                  value: "R\$ ${_totalProfit.toStringAsFixed(2)}",
                  icon: Icons.trending_up,
                  iconColor: _totalProfit >= 0 ? AppColors.green : AppColors.red,
                  valueColor: _totalProfit >= 0 ? AppColors.green : AppColors.red,
                ),
                GTMetricCard(
                  title: "Greens",
                  value: "$_greenCount",
                  icon: Icons.check_circle,
                  iconColor: AppColors.green,
                ),
                GTMetricCard(
                  title: "Reds",
                  value: "$_redCount",
                  icon: Icons.cancel,
                  iconColor: AppColors.red,
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Botão Nova Aposta
            GTButton(
              text: "Nova Aposta",
              icon: Icons.add,
              onPressed: () async {
                final newBet = await Navigator.push<BetModel>(
                  context,
                  MaterialPageRoute(builder: (context) => const AddBetPage()),
                );

                if (newBet != null) {
                  setState(() {
                    _bets.insert(0, newBet); // Adiciona no início da lista
                  });
                }
              },
            ),
            const SizedBox(height: 28),

            // Seção de Últimas Apostas
            const Text(
              "Últimas Apostas",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.text,
              ),
            ),
            const SizedBox(height: 12),

            // Lista com o novo GTBetCard ou mensagem de vazio
            if (_bets.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Center(
                  child: Text(
                    "Nenhuma aposta cadastrada ainda.",
                    style: TextStyle(color: AppColors.subtitle),
                  ),
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _bets.length,
                itemBuilder: (context, index) {
                  final bet = _bets[index];
                  return GTBetCard(
                    bet: bet,
                    onStatusChanged: (newStatus, cashoutVal) {
                      setState(() {
                        bet.status = newStatus;
                        bet.cashoutValue = cashoutVal;
                      });
                    },
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}