import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../models/bet_model.dart';
import '../models/bet_status.dart';

class GTBetCard extends StatelessWidget {
  final BetModel bet;
  final Function(
    BetStatus status,
    double? cashoutValue,
  ) onStatusChanged;
  final VoidCallback? onDelete;
  final VoidCallback? onEdit;

  const GTBetCard({
    super.key,
    required this.bet,
    required this.onStatusChanged,
    this.onDelete,
    this.onEdit,
  });

  void _showStatusDialog(BuildContext context) {
    final cashoutController = TextEditingController();

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(20),
        ),
      ),
      builder: (bottomSheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Atualizar Status da Aposta',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.text,
                  ),
                ),
                const SizedBox(height: 16),
                if (onEdit != null)
                  ListTile(
                    leading: const Icon(
                      Icons.edit_outlined,
                      color: AppColors.primary,
                    ),
                    title: const Text('Editar aposta'),
                    subtitle: const Text(
                      'Alterar jogo, campeonato, mercado, odd ou stake',
                    ),
                    onTap: () {
                      Navigator.pop(context);
                      onEdit?.call();
                    },
                  ),
                ListTile(
                  leading: const Icon(
                    Icons.check_circle,
                    color: AppColors.green,
                  ),
                  title: const Text('Green (Ganhou)'),
                  onTap: () {
                    Navigator.pop(bottomSheetContext);
                    onStatusChanged(
                      BetStatus.green,
                      null,
                    );
                  },
                ),

                ListTile(
                  leading: const Icon(
                    Icons.cancel,
                    color: AppColors.red,
                  ),
                  title: const Text('Red (Perdeu)'),
                  onTap: () {
                    Navigator.pop(bottomSheetContext);
                    onStatusChanged(
                      BetStatus.red,
                      null,
                    );
                  },
                ),

                ListTile(
                  leading: const Icon(
                    Icons.monetization_on,
                    color: Colors.amber,
                  ),
                  title: const Text(
                    'Cash Out (Encerramento)',
                  ),
                  subtitle: const Text(
                    'Informe quanto recebeu de retorno',
                  ),
                  onTap: () {
                    Navigator.pop(bottomSheetContext);

                    _showCashoutInputDialog(
                      context,
                      cashoutController,
                    );
                  },
                ),

                ListTile(
                  leading: const Icon(
                    Icons.undo,
                    color: Colors.blue,
                  ),
                  title: const Text(
                    'Anulada / Cancelada',
                  ),
                  subtitle: const Text(
                    'Retorno integral da stake '
                    '(R\$ 0,00 lucro)',
                  ),
                  onTap: () {
                    Navigator.pop(bottomSheetContext);
                    onStatusChanged(
                      BetStatus.cancelled,
                      null,
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showCashoutInputDialog(
    BuildContext context,
    TextEditingController controller,
  ) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Valor do Cash Out'),
          content: TextField(
            controller: controller,
            keyboardType:
                const TextInputType.numberWithOptions(
              decimal: true,
            ),
            decoration: const InputDecoration(
              hintText: 'Ex: 3.25 ou 1.54',
              prefixText: 'R\$ ',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
              ),
              onPressed: () {
                final value = double.tryParse(
                  controller.text.replaceAll(',', '.'),
                );

                if (value == null || value < 0) {
                  ScaffoldMessenger.of(dialogContext)
                      .showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Informe um valor válido.',
                      ),
                    ),
                  );
                  return;
                }

                Navigator.pop(dialogContext);

                onStatusChanged(
                  BetStatus.cashout,
                  value,
                );
              },
              child: const Text(
                'Salvar Cash Out',
                style: TextStyle(
                  color: Colors.white,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<bool> _confirmDelete(
    BuildContext context,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Excluir aposta?'),
          content: Text(
            'A aposta "${bet.match}" será removida '
            'permanentemente.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  false,
                );
              },
              child: const Text('Cancelar'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  true,
                );
              },
              child: const Text(
                'Excluir',
                style: TextStyle(
                  color: AppColors.red,
                ),
              ),
            ),
          ],
        );
      },
    );

    return confirmed ?? false;
  }

  @override
  Widget build(BuildContext context) {
    late final Color statusColor;
    late final IconData statusIcon;
    late final String statusText;

    switch (bet.status) {
      case BetStatus.green:
        statusColor = AppColors.green;
        statusIcon = Icons.check_circle;
        statusText =
            '+R\$ ${bet.profit.toStringAsFixed(2)}';

      case BetStatus.red:
        statusColor = AppColors.red;
        statusIcon = Icons.cancel;
        statusText =
            '-R\$ ${bet.stake.toStringAsFixed(2)}';

      case BetStatus.cashout:
        statusColor = Colors.amber.shade800;
        statusIcon = Icons.monetization_on;

        statusText = bet.profit >= 0
            ? '+R\$ ${bet.profit.toStringAsFixed(2)}'
            : '-R\$ ${bet.profit.abs().toStringAsFixed(2)}';

      case BetStatus.cancelled:
        statusColor = Colors.blue;
        statusIcon = Icons.undo;
        statusText = 'R\$ 0,00';

      case BetStatus.pending:
        statusColor = Colors.grey;
        statusIcon = Icons.hourglass_top;
        statusText = 'Pendente';
    }

    return Dismissible(
      key: ValueKey(bet.id),
      direction: onDelete == null
          ? DismissDirection.none
          : DismissDirection.endToStart,
      confirmDismiss: (_) {
        return _confirmDelete(context);
      },
      onDismissed: (_) {
        onDelete?.call();
      },
      background: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.only(right: 24),
        alignment: Alignment.centerRight,
        decoration: BoxDecoration(
          color: AppColors.red,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Icon(
              Icons.delete_outline,
              color: Colors.white,
            ),
            SizedBox(width: 8),
            Text(
              'Excluir',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
      child: Card(
        margin: const EdgeInsets.only(bottom: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        elevation: 1,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () {
            _showStatusDialog(context);
          },
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        bet.competition,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.subtitle,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      padding:
                          const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(
                          alpha: 0.12,
                        ),
                        borderRadius:
                            BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            statusIcon,
                            size: 14,
                            color: statusColor,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            statusText,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: statusColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),

                Text(
                  bet.match,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.text,
                  ),
                ),
                const SizedBox(height: 4),

                Text(
                  'Mercado: ${bet.market}',
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.text,
                  ),
                ),

                const Divider(height: 16),

                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Odd: ${bet.odd.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        'Stake: R\$ '
                        '${bet.stake.toStringAsFixed(2)}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        'Confiança: '
                        '${bet.confidence}/10',
                        textAlign: TextAlign.end,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.subtitle,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}