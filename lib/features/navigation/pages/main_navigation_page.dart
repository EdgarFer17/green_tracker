import 'package:flutter/material.dart';

import '../../../controllers/dashboard_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../dashboard/pages/dashboard_page.dart';
import '../../history/pages/history_page.dart';
import '../../profile/pages/profile_page.dart';
import '../../statistics/pages/statistics_page.dart';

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
    return const [
      DashboardPage(),
      StatisticsPage(),
      HistoryPage(),
      ProfilePage(),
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
        indicatorColor: AppColors.primary.withValues(
          alpha: 0.14,
        ),
        onDestinationSelected: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(
              Icons.home_outlined,
            ),
            selectedIcon: Icon(
              Icons.home_rounded,
            ),
            label: 'Início',
          ),
          NavigationDestination(
            icon: Icon(
              Icons.bar_chart_outlined,
            ),
            selectedIcon: Icon(
              Icons.bar_chart_rounded,
            ),
            label: 'Estatísticas',
          ),
          NavigationDestination(
            icon: Icon(
              Icons.history_outlined,
            ),
            selectedIcon: Icon(
              Icons.history_rounded,
            ),
            label: 'Histórico',
          ),
          NavigationDestination(
            icon: Icon(
              Icons.person_outline,
            ),
            selectedIcon: Icon(
              Icons.person,
            ),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }
}