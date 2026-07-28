import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'features/navigation/pages/main_navigation_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Green Tracker',
      theme: AppTheme.light,
      home: const MainNavigationPage(),
    );
  }
}