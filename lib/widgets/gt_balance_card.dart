import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';

class GTBalanceCard extends StatelessWidget {
  final double currentBankroll;
  final double bettingProfit;
  final VoidCallback? onTap;

  const GTBalanceCard({
    super.key,
    required this.currentBankroll,
    required this.bettingProfit,
    this.onTap,
  });

  bool get _hasProfit => bettingProfit >= 0;

  String _formatMoney(double value) {
    final absoluteValue = value.abs().toStringAsFixed(2);

    return absoluteValue.replaceAll('.', ',');
  }

  @override
  Widget build(BuildContext context) {
    final profitColor = _hasProfit
        ? const Color(0xFFBBF7D0)
        : const Color(0xFFFECACA);

    final profitIcon = _hasProfit
        ? Icons.trending_up_rounded
        : Icons.trending_down_rounded;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Ink(
          width: double.infinity,
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.primary,
                Color(0xFF15803D),
              ],
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.25),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Banca atual',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: const Icon(
                      Icons.account_balance_wallet_outlined,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  'R\$ ${_formatMoney(currentBankroll)}',
                  maxLines: 1,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 36,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -1,
                  ),
                ),
              ),
              const SizedBox(height: 18),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      profitIcon,
                      size: 18,
                      color: profitColor,
                    ),
                    const SizedBox(width: 7),
                    Text(
                      '${_hasProfit ? '+' : '-'}'
                      'R\$ ${_formatMoney(bettingProfit)}',
                      style: TextStyle(
                        color: profitColor,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Text(
                      'em apostas',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),

              if (onTap != null) ...[
                const SizedBox(height: 18),
                const Row(
                  children: [
                    Text(
                      'Ver gestão da banca',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(width: 4),
                    Icon(
                      Icons.arrow_forward_rounded,
                      color: Colors.white,
                      size: 17,
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}