import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../models/bet_model.dart';
import '../models/bet_status.dart';

class GTBetCard extends StatelessWidget {
  final BetModel bet;
  final Function(BetStatus status, double? cashoutValue) onStatusChanged;

  const GTBetCard({
    super.key,
    required this.bet,
    required this.onStatusChanged,
  });

  void _showStatusDialog(BuildContext context) {
    final cashoutController = TextEditingController();

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Atualizar Status da Aposta',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.text),
              ),
              const SizedBox(height: 16),

              // Botão Green
              ListTile(
                leading: const Icon(Icons.check_circle, color: AppColors.green),
                title: const Text('Green (Ganhou)'),
                onTap: () {
                  Navigator.pop(context);
                  onStatusChanged(BetStatus.green, null);
                },
              ),

              // Botão Red
              ListTile(
                leading: const Icon(Icons.cancel, color: AppColors.red),
                title: const Text('Red (Perdeu)'),
                onTap: () {
                  Navigator.pop(context);
                  onStatusChanged(BetStatus.red, null);
                },
              ),

              // Botão Cash Out
              ListTile(
                leading: const Icon(Icons.monetization_on, color: Colors.amber),
                title: const Text('Cash Out (Encerramento)'),
                subtitle: const Text('Informe quanto recebeu de retorno'),
                onTap: () {
                  Navigator.pop(context);
                  _showCashoutInputDialog(context, cashoutController);
                },
              ),

              // Botão Cancelar / Anular
              ListTile(
                leading: const Icon(Icons.undo, color: Colors.blue),
                title: const Text('Anulada / Cancelada'),
                subtitle: const Text('Retorno integral da stake (R\$ 0,00 lucro)'),
                onTap: () {
                  Navigator.pop(context);
                  onStatusChanged(BetStatus.cancelled, null);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showCashoutInputDialog(BuildContext context, TextEditingController controller) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Valor do Cash Out'),
          content: TextField(
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              hintText: 'Ex: 3.25 ou 1.54',
              prefixText: 'R\$ ',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
              onPressed: () {
                final val = double.tryParse(controller.text.replaceAll(',', '.'));
                if (val != null) {
                  Navigator.pop(context);
                  onStatusChanged(BetStatus.cashout, val);
                }
              },
              child: const Text('Salvar Cash Out', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    Color statusColor;
    IconData statusIcon;
    String statusText;

    switch (bet.status) {
      case BetStatus.green:
        statusColor = AppColors.green;
        statusIcon = Icons.check_circle;
        statusText = '+R\$ ${bet.profit.toStringAsFixed(2)}';
        break;
      case BetStatus.red:
        statusColor = AppColors.red;
        statusIcon = Icons.cancel;
        statusText = '-R\$ ${bet.stake.toStringAsFixed(2)}';
        break;
      case BetStatus.cashout:
        statusColor = Colors.amber.shade800;
        statusIcon = Icons.monetization_on;
        statusText = bet.profit >= 0 ? '+R\$ ${bet.profit.toStringAsFixed(2)}' : '-R\$ ${bet.profit.abs().toStringAsFixed(2)}';
        break;
      case BetStatus.cancelled:
        statusColor = Colors.blue;
        statusIcon = Icons.undo;
        statusText = 'R\$ 0,00';
        break;
      case BetStatus.pending:
      default:
        statusColor = Colors.grey;
        statusIcon = Icons.hourglass_top;
        statusText = 'Pendente';
        break;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 1,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _showStatusDialog(context),
        child: Padding(
          padding: const EdgeInsets.all(14.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    bet.competition,
                    style: const TextStyle(fontSize: 12, color: AppColors.subtitle, fontWeight: FontWeight.bold),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      children: [
                        Icon(statusIcon, size: 14, color: statusColor),
                        const SizedBox(width: 4),
                        Text(
                          statusText,
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: statusColor),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                bet.match,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.text),
              ),
              const SizedBox(height: 4),
              Text(
                'Mercado: ${bet.market}',
                style: const TextStyle(fontSize: 14, color: AppColors.text),
              ),
              const Divider(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Odd: ${bet.odd.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w600)),
                  Text('Stake: R\$ ${bet.stake.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w600)),
                  Text('Confianca: ${bet.confidence}/10', style: const TextStyle(fontSize: 12, color: AppColors.subtitle)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}