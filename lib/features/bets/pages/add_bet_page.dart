import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../widgets/gt_button.dart';
import '../../../widgets/gt_input.dart';

class AddBetPage extends StatefulWidget {
  const AddBetPage({super.key});

  @override
  State<AddBetPage> createState() => _AddBetPageState();
}

class _AddBetPageState extends State<AddBetPage> {
  final _formKey = GlobalKey<FormState>();

  // Controllers dos campos
  final _matchController = TextEditingController();
  final _competitionController = TextEditingController();
  final _marketController = TextEditingController();
  final _oddController = TextEditingController();
  final _stakeController = TextEditingController();
  final _obsController = TextEditingController();

  double _confidenceLevel = 5; // Confiança de 1 a 10

  @override
  void dispose() {
    _matchController.dispose();
    _competitionController.dispose();
    _marketController.dispose();
    _oddController.dispose();
    _stakeController.dispose();
    _obsController.dispose();
    super.dispose();
  }

  void _saveBet() {
    if (_formKey.currentState!.validate()) {
      // Por enquanto apenas valida a interface e fecha a tela
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Aposta salva com sucesso (Simulação)!"),
          backgroundColor: AppColors.primary,
        ),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Nova Aposta"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Jogo / Partida
              GTInput(
                label: "Partida / Jogo",
                hint: "Ex: Flamengo x Vasco",
                controller: _matchController,
                prefixIcon: Icons.sports_soccer,
                validator: (value) =>
                    value == null || value.isEmpty ? "Informe a partida" : null,
              ),
              const SizedBox(height: 16),

              // Campeonato
              GTInput(
                label: "Campeonato / Torneio",
                hint: "Ex: Brasileirão Série A, Champions League",
                controller: _competitionController,
                prefixIcon: Icons.emoji_events,
                validator: (value) =>
                    value == null || value.isEmpty ? "Informe o campeonato" : null,
              ),
              const SizedBox(height: 16),

              // Mercado
              GTInput(
                label: "Mercado",
                hint: "Ex: Over 2.5 Gols, Ambas Marcam, ML",
                controller: _marketController,
                prefixIcon: Icons.analytics,
                validator: (value) =>
                    value == null || value.isEmpty ? "Informe o mercado" : null,
              ),
              const SizedBox(height: 16),

              // Odd e Stake lado a lado
              Row(
                children: [
                  Expanded(
                    child: GTInput(
                      label: "Odd",
                      hint: "Ex: 1.85",
                      controller: _oddController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      prefixIcon: Icons.show_chart,
                      validator: (value) =>
                          value == null || value.isEmpty ? "Informe a odd" : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GTInput(
                      label: "Valor Apostado (R\$)",
                      hint: "Ex: 2.00",
                      controller: _stakeController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      prefixIcon: Icons.attach_money,
                      validator: (value) =>
                          value == null || value.isEmpty ? "Informe a stake" : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Nível de Confiança (1 a 10)
              Text(
                "Nível de Confiança: ${_confidenceLevel.toInt()}/10",
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.text,
                ),
              ),
              Slider(
                value: _confidenceLevel,
                min: 1,
                max: 10,
                divisions: 9,
                activeColor: AppColors.primary,
                label: _confidenceLevel.toInt().toString(),
                onChanged: (value) {
                  setState(() {
                    _confidenceLevel = value;
                  });
                },
              ),
              const SizedBox(height: 16),

              // Observações
              GTInput(
                label: "Observações (Opcional)",
                hint: "Ex: Time titular desfalcado, aposta de valor...",
                controller: _obsController,
                prefixIcon: Icons.notes,
              ),
              const SizedBox(height: 32),

              // Botão de Salvar
              GTButton(
                text: "Cadastrar Aposta",
                icon: Icons.check,
                onPressed: _saveBet,
              ),
            ],
          ),
        ),
      ),
    );
  }
}