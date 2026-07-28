import 'package:flutter/material.dart';

import '../../../controllers/bankroll_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/bankroll_movement.dart';
import '../../../models/bet_model.dart';
import '../../../models/movement_type.dart';
import '../../../services/bankroll_service.dart';
import '../../../widgets/gt_metric_card.dart';

class BankrollPage extends StatefulWidget {
  final List<BetModel>? bets;

  const BankrollPage({
    super.key,
    this.bets,
  });

  @override
  State<BankrollPage> createState() => _BankrollPageState();
}

class _BankrollPageState extends State<BankrollPage> {
  late final BankrollController _controller;

  @override
  void initState() {
    super.initState();

    _controller = BankrollController();
    _controller.addListener(_refresh);
    _controller.loadMovements();
  }

  void _refresh() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_refresh);
    _controller.dispose();

    super.dispose();
  }

  void _showMessage(
    String message, {
    bool isError = false,
  }) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor:
            isError ? AppColors.red : AppColors.primary,
      ),
    );
  }

  String _movementTitle(MovementType type) {
    switch (type) {
      case MovementType.deposit:
        return 'Depósito';

      case MovementType.withdrawal:
        return 'Saque';

      case MovementType.bonus:
        return 'Bônus';

      case MovementType.casino:
        return 'Cassino / Giros';

      case MovementType.freebet:
        return 'Freebet convertida';

      case MovementType.adjustment:
        return 'Ajuste manual';
    }
  }

  IconData _movementIcon(MovementType type) {
    switch (type) {
      case MovementType.deposit:
        return Icons.add_circle_outline;

      case MovementType.withdrawal:
        return Icons.remove_circle_outline;

      case MovementType.bonus:
        return Icons.card_giftcard;

      case MovementType.casino:
        return Icons.casino_outlined;

      case MovementType.freebet:
        return Icons.confirmation_number_outlined;

      case MovementType.adjustment:
        return Icons.tune;
    }
  }

  Color _movementColor(BankrollMovement movement) {
    return movement.signedAmount >= 0
        ? AppColors.green
        : AppColors.red;
  }

  Future<void> _openMovementForm() async {
    MovementType selectedType = MovementType.deposit;

    final amountController = TextEditingController();
    final descriptionController = TextEditingController();

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                20,
                20,
                MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 42,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Nova movimentação',
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                        color: AppColors.text,
                      ),
                    ),
                    const SizedBox(height: 20),

                    const Text(
                      'Tipo',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.text,
                      ),
                    ),
                    const SizedBox(height: 6),

                    DropdownButtonFormField<MovementType>(
                      initialValue: selectedType,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: AppColors.card,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      items: MovementType.values.map((type) {
                        return DropdownMenuItem(
                          value: type,
                          child: Text(_movementTitle(type)),
                        );
                      }).toList(),
                      onChanged: (type) {
                        if (type == null) {
                          return;
                        }

                        setModalState(() {
                          selectedType = type;
                        });
                      },
                    ),
                    const SizedBox(height: 16),

                    const Text(
                      'Valor',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.text,
                      ),
                    ),
                    const SizedBox(height: 6),

                    TextField(
                      controller: amountController,
                      keyboardType:
                          const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Ex: 50,00',
                        prefixText: 'R\$ ',
                        filled: true,
                        fillColor: AppColors.card,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    const Text(
                      'Descrição',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.text,
                      ),
                    ),
                    const SizedBox(height: 6),

                    TextField(
                      controller: descriptionController,
                      decoration: InputDecoration(
                        hintText: 'Ex: Depósito inicial na Betano',
                        filled: true,
                        fillColor: AppColors.card,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.save_outlined),
                        label: const Text('Salvar movimentação'),
                        onPressed: () async {
                          final amount = double.tryParse(
                            amountController.text
                                .trim()
                                .replaceAll(',', '.'),
                          );

                          if (amount == null || amount == 0) {
                            ScaffoldMessenger.of(sheetContext)
                                .showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Informe um valor válido.',
                                ),
                              ),
                            );
                            return;
                          }

                          var normalizedAmount = amount.abs();

                          // No ajuste manual, permitimos valor negativo.
                          if (selectedType ==
                                  MovementType.adjustment &&
                              amount < 0) {
                            normalizedAmount = amount;
                          }

                          final description =
                              descriptionController.text.trim();

                          final result =
                              await _controller.addMovement(
                            type: selectedType,
                            amount: normalizedAmount,
                            description: description.isEmpty
                                ? _movementTitle(selectedType)
                                : description,
                          );

                          if (!sheetContext.mounted) {
                            return;
                          }

                          Navigator.pop(sheetContext, result);
                        },
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    if (!mounted || saved == null) {
      return;
    }

    if (saved) {
      _showMessage('Movimentação salva com sucesso.');
    } else {
      _showMessage(
        'Não foi possível salvar a movimentação.',
        isError: true,
      );
    }
  }

  Future<void> _confirmDelete(
    BankrollMovement movement,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Excluir movimentação?'),
          content: Text(
            'A movimentação "${movement.description}" será removida.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancelar'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text(
                'Excluir',
                style: TextStyle(color: AppColors.red),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true) {
      return;
    }

    final removed =
        await _controller.removeMovement(movement.id);

    if (!mounted) {
      return;
    }

    if (removed) {
      _showMessage('Movimentação excluída.');
    } else {
      _showMessage(
        'Não foi possível excluir a movimentação.',
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final service = BankrollService(
      bets: widget.bets ?? const [],
      movements: _controller.movements,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Gestão de Banca',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openMovementForm,
        icon: const Icon(Icons.add),
        label: const Text('Movimentação'),
      ),
      body: _controller.isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : RefreshIndicator(
              onRefresh: _controller.loadMovements,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  16,
                  16,
                  16,
                  100,
                ),
                children: [
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics:
                        const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.35,
                    children: [
                      GTMetricCard(
                        title: 'Banca Atual',
                        value:
                            'R\$ ${service.currentBankroll.toStringAsFixed(2)}',
                        icon: Icons.account_balance_wallet_outlined,
                        iconColor: Colors.blue,
                      ),
                      GTMetricCard(
                        title: 'Lucro em Apostas',
                        value:
                            'R\$ ${service.bettingProfit.toStringAsFixed(2)}',
                        icon: Icons.trending_up,
                        iconColor: service.bettingProfit >= 0
                            ? AppColors.green
                            : AppColors.red,
                        valueColor: service.bettingProfit >= 0
                            ? AppColors.green
                            : AppColors.red,
                      ),
                      GTMetricCard(
                        title: 'Total Depositado',
                        value:
                            'R\$ ${service.totalDeposits.toStringAsFixed(2)}',
                        icon: Icons.arrow_downward,
                        iconColor: AppColors.green,
                      ),
                      GTMetricCard(
                        title: 'Total Sacado',
                        value:
                            'R\$ ${service.totalWithdrawals.toStringAsFixed(2)}',
                        icon: Icons.arrow_upward,
                        iconColor: Colors.orange,
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: AppColors.border,
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.analytics_outlined,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Text(
                            'Resultado geral',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: AppColors.text,
                            ),
                          ),
                        ),
                        Text(
                          'R\$ ${service.overallResult.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: service.overallResult >= 0
                                ? AppColors.green
                                : AppColors.red,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),

                  const Text(
                    'Extrato da banca',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.text,
                    ),
                  ),
                  const SizedBox(height: 12),

                  if (_controller.movements.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Column(
                        children: [
                          Icon(
                            Icons.receipt_long_outlined,
                            size: 42,
                            color: AppColors.subtitle,
                          ),
                          SizedBox(height: 10),
                          Text(
                            'Nenhuma movimentação cadastrada.',
                            style: TextStyle(
                              color: AppColors.subtitle,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    ..._controller.movements.map((movement) {
                      final color = _movementColor(movement);

                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          leading: Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: color.withValues(alpha: 0.10),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              _movementIcon(movement.type),
                              color: color,
                            ),
                          ),
                          title: Text(
                            movement.description,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          subtitle: Text(
                            _movementTitle(movement.type),
                          ),
                          trailing: Text(
                            '${movement.signedAmount >= 0 ? '+' : '-'}'
                            'R\$ ${movement.signedAmount.abs().toStringAsFixed(2)}',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: color,
                            ),
                          ),
                          onLongPress: () {
                            _confirmDelete(movement);
                          },
                        ),
                      );
                    }),
                ],
              ),
            ),
    );
  }
}