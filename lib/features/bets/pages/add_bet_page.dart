import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/bet_model.dart';
import '../../../models/bet_status.dart';
import '../../../widgets/gt_button.dart';
import '../../../widgets/gt_input.dart';

class AddBetPage extends StatefulWidget {
  const AddBetPage({super.key});

  @override
  State<AddBetPage> createState() => _AddBetPageState();
}

class _AddBetPageState extends State<AddBetPage> {
  final _formKey = GlobalKey<FormState>();

  final _matchController = TextEditingController();
  final _competitionController = TextEditingController();
  final _marketController = TextEditingController();
  final _oddController = TextEditingController();
  final _stakeController = TextEditingController();
  final _observationController = TextEditingController();

  double _confidence = 5;

  // Lista base de campeonatos para a sugestão
  static const List<String> _competitionsList = [
    'Brasileirão Série A',
    'Brasileirão Série B',
    'Brasileirão Série C',
    'Copa do Brasil',
    'Copa Libertadores',
    'Copa Sul-Americana',
    'Premier League',
    'La Liga',
    'Champions League',
    'Serie A Italiana',
    'Bundesliga',
    'Ligue 1',
    'NBA',
  ];

  @override
  void dispose() {
    _matchController.dispose();
    _competitionController.dispose();
    _marketController.dispose();
    _oddController.dispose();
    _stakeController.dispose();
    _observationController.dispose();
    super.dispose();
  }

  void _saveBet() {
    if (_formKey.currentState!.validate()) {
      final newBet = BetModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        match: _matchController.text,
        competition: _competitionController.text,
        market: _marketController.text,
        odd: double.parse(_oddController.text.replaceAll(',', '.')),
        stake: double.parse(_stakeController.text.replaceAll(',', '.')),
        confidence: _confidence.toInt(),
        date: DateTime.now(),
        status: BetStatus.pending,
        observation: _observationController.text.isNotEmpty ? _observationController.text : null,
      );

      Navigator.pop(context, newBet);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nova Aposta'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GTInput(
                label: 'Confronto / Jogo',
                hint: 'Ex: Flamengo vs Vasco',
                controller: _matchController,
                prefixIcon: Icons.sports_soccer,
                validator: (val) => val == null || val.isEmpty ? 'Informe o jogo' : null,
              ),
              const SizedBox(height: 16),

              // CAMPO DE CAMPEONATO COM AUTOCOMPLETE
              const Text(
                'Campeonato',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.text,
                ),
              ),
              const SizedBox(height: 6),
              RawAutocomplete<String>(
                optionsBuilder: (TextEditingValue textEditingValue) {
                  if (textEditingValue.text.isEmpty) {
                    return const Iterable<String>.empty();
                  }
                  return _competitionsList.where((String option) {
                    return option.toLowerCase().contains(textEditingValue.text.toLowerCase());
                  });
                },
                onSelected: (String selection) {
                  _competitionController.text = selection;
                },
                fieldViewBuilder: (context, controller, focusNode, onFieldSubmitted) {
                  // Sincroniza o controller interno do Autocomplete com o nosso controller principal
                  controller.addListener(() {
                    _competitionController.text = controller.text;
                  });

                  return TextFormField(
                    controller: controller,
                    focusNode: focusNode,
                    validator: (val) => val == null || val.isEmpty ? 'Informe o campeonato' : null,
                    decoration: InputDecoration(
                      hintText: 'Ex: Brasileirão Série A, Premier League...',
                      hintStyle: const TextStyle(color: AppColors.subtitle, fontSize: 14),
                      prefixIcon: const Icon(Icons.emoji_events_outlined, color: AppColors.subtitle, size: 20),
                      filled: true,
                      fillColor: AppColors.card,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: Colors.grey.shade300, width: 1),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
                      ),
                    ),
                  );
                },
                optionsViewBuilder: (context, onSelected, options) {
                  return Align(
                    alignment: Alignment.topLeft,
                    child: Material(
                      elevation: 4,
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        width: MediaQuery.of(context).size.width - 32,
                        color: AppColors.card,
                        child: ListView.builder(
                          padding: EdgeInsets.zero,
                          shrinkWrap: true,
                          itemCount: options.length,
                          itemBuilder: (BuildContext context, int index) {
                            final option = options.elementAt(index);
                            return ListTile(
                              title: Text(option),
                              onTap: () => onSelected(option),
                            );
                          },
                        ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),

              GTInput(
                label: 'Mercado',
                hint: 'Ex: Ambas Marcam / +2.5 Gols / Vitória',
                controller: _marketController,
                prefixIcon: Icons.analytics_outlined,
                validator: (val) => val == null || val.isEmpty ? 'Informe o mercado' : null,
              ),
              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: GTInput(
                      label: 'Odd',
                      hint: 'Ex: 1.85',
                      controller: _oddController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      prefixIcon: Icons.show_chart,
                      validator: (val) => val == null || val.isEmpty ? 'Informe a odd' : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GTInput(
                      label: 'Valor (R\$)',
                      hint: 'Ex: 2.00',
                      controller: _stakeController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      prefixIcon: Icons.attach_money,
                      validator: (val) => val == null || val.isEmpty ? 'Informe o valor' : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              Text(
                'Confiança: ${_confidence.toInt()}/10',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.text,
                ),
              ),
              Slider(
                value: _confidence,
                min: 1,
                max: 10,
                divisions: 9,
                activeColor: AppColors.primary,
                label: _confidence.toInt().toString(),
                onChanged: (val) {
                  setState(() {
                    _confidence = val;
                  });
                },
              ),
              const SizedBox(height: 16),

              GTInput(
                label: 'Observações (Opcional)',
                hint: 'Ex: Time reserva, campo neutro...',
                controller: _observationController,
                prefixIcon: Icons.notes,
              ),
              const SizedBox(height: 28),

              GTButton(
                text: 'Salvar Aposta',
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