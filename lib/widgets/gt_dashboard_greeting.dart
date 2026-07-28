import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';

class GTDashboardGreeting extends StatelessWidget {
  final double hitRate;
  final int pendingBets;

  const GTDashboardGreeting({
    super.key,
    required this.hitRate,
    required this.pendingBets,
  });

  String get _greeting {
    final hour = DateTime.now().hour;

    if (hour < 12) {
      return 'Bom dia';
    }

    if (hour < 18) {
      return 'Boa tarde';
    }

    return 'Boa noite';
  }

  String get _emoji {
    final hour = DateTime.now().hour;

    if (hour < 12) {
      return '☀️';
    }

    if (hour < 18) {
      return '👋';
    }

    return '🌙';
  }

  String get _message {
    if (pendingBets > 0) {
      return pendingBets == 1
          ? 'Você tem 1 aposta aguardando resultado.'
          : 'Você tem $pendingBets apostas aguardando resultado.';
    }

    if (hitRate > 0) {
      return 'Sua taxa de acerto atual é ${hitRate.toStringAsFixed(0)}%.';
    }

    return 'Registre suas apostas e acompanhe sua evolução.';
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        bottom: 18,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$_greeting $_emoji',
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: AppColors.text,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            _message,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.subtitle,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}