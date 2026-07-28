import 'package:flutter/material.dart';
import 'features/dashboard/pages/dashboard_page.dart';
import 'models/bet_model.dart';
import 'models/bet_status.dart';
import 'repositories/bet_repository.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(home: DashboardPage());
  }
}
