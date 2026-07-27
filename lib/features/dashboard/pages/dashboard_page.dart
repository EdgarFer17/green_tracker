import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../widgets/gt_button.dart';
import '../../../widgets/gt_metric_card.dart';
import '../../bets/pages/add_bet_page.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
            // Grid de Métricas (Banca, Lucro, Greens, Reds)
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.4,
              children: const [
                GTMetricCard(
                  title: "Banca Atual",
                  value: "R\$ 10,00",
                  icon: Icons.account_balance_wallet,
                  iconColor: Colors.blue,
                ),
                GTMetricCard(
                  title: "Lucro Total",
                  value: "R\$ 0,00",
                  icon: Icons.trending_up,
                  iconColor: AppColors.green,
                  valueColor: AppColors.green,
                ),
                GTMetricCard(
                  title: "Greens",
                  value: "0",
                  icon: Icons.check_circle,
                  iconColor: AppColors.green,
                ),
                GTMetricCard(
                  title: "Reds",
                  value: "0",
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
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AddBetPage(),
                  ),
                );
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

            // Placeholder quando não houver apostas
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
            ),
          ],
        ),
      ),
    );
  }
}