import 'package:flutter/material.dart';

import '../../../controllers/dashboard_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../bankroll/pages/bankroll_page.dart';
import '../../dashboard/pages/dashboard_page.dart';
import '../../history/pages/history_page.dart';

class MainNavigationPage extends StatefulWidget {
  const MainNavigationPage({super.key});

  @override
  State<MainNavigationPage> createState() =>
      _MainNavigationPageState();
}

class _MainNavigationPageState extends State<MainNavigationPage> {
  int _currentIndex = 0;

  late final DashboardController _dashboardController;

  @override
  void initState() {
    super.initState();

    _dashboardController = DashboardController();
    _dashboardController.loadBets();
  }

  @override
  void dispose() {
    _dashboardController.dispose();
    super.dispose();
  }

  List<Widget> get _pages {
    return [
      const DashboardPage(),
      const HistoryPage(),
      BankrollPage(
        bets: _dashboardController.bets,
      ),
      const _SettingsPlaceholder(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        indicatorColor:
            AppColors.primary.withValues(alpha: 0.14),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Início',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history_rounded),
            label: 'Histórico',
          ),
          NavigationDestination(
            icon: Icon(
              Icons.account_balance_wallet_outlined,
            ),
            selectedIcon: Icon(
              Icons.account_balance_wallet_rounded,
            ),
            label: 'Banca',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings_rounded),
            label: 'Ajustes',
          ),
        ],
      ),
    );
  }
}

class _SettingsPlaceholder extends StatelessWidget {
  const _SettingsPlaceholder();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Text(
          'Configurações em breve.',
        ),
      ),
    );
  }
}