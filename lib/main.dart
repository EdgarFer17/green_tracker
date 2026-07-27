import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'features/dashboard/pages/dashboard_page.dart';

void main() {
  runApp(const GreenTrackerApp());
}

class GreenTrackerApp extends StatelessWidget {
  const GreenTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Green Tracker',
      theme: AppTheme.light,
      home: const DashboardPage(),
    );
  }
}