import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../features/history/pages/history_page.dart';
class GTDrawer extends StatelessWidget {
  const GTDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: AppColors.background,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          const DrawerHeader(
            decoration: BoxDecoration(
              color: AppColors.primary,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Icon(
                  Icons.analytics_outlined,
                  size: 40,
                  color: Colors.white,
                ),
                SizedBox(height: 12),
                Text(
                  'Green Tracker',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Diário Estatístico de Apostas',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.dashboard_outlined, color: AppColors.text),
            title: const Text('Dashboard'),
            selected: true,
            selectedTileColor: AppColors.primary.withValues(alpha: 0.1),
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: const Icon(Icons.history_outlined, color: AppColors.text),
            title: const Text('Histórico de Apostas'),
            onTap: () {
              Navigator.pop(context);

              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const HistoryPage(),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.pie_chart_outline, color: AppColors.text),
            title: const Text('Estatísticas Avançadas'),
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: const Icon(Icons.account_balance_outlined, color: AppColors.text),
            title: const Text('Gestão de Banca'),
            onTap: () => Navigator.pop(context),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.settings_outlined, color: AppColors.text),
            title: const Text('Configurações'),
            onTap: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }
}