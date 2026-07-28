import 'package:flutter/material.dart';

import '../../../core/constants/bet_markets.dart';
import '../../../core/constants/competitions.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/bet_model.dart';
import '../../../models/bet_status.dart';
import '../../../widgets/gt_button.dart';
import '../../../widgets/gt_input.dart';

class AddBetPage extends StatefulWidget {
  final BetModel? betToEdit;

  const AddBetPage({
    super.key,
    this.betToEdit,
  });

  bool get isEditing => betToEdit != null;

  @override
  State<AddBetPage> createState() => _AddBetPageState();
}

class _AddBetPageState extends State<AddBetPage> {
  final GlobalKey<FormState> _formKey =
      GlobalKey<FormState>();

  final TextEditingController _matchController =
      TextEditingController();

  final TextEditingController _competitionController =
      TextEditingController();

  final TextEditingController _marketController =
      TextEditingController();

  final TextEditingController _oddController =
      TextEditingController();

  final TextEditingController _stakeController =
      TextEditingController();

  final TextEditingController _observationController =
      TextEditingController();

  final FocusNode _competitionFocusNode = FocusNode();
  final FocusNode _marketFocusNode = FocusNode();

  double _confidence = 5;

  @override
  void initState() {
    super.initState();

    final bet = widget.betToEdit;

    if (bet == null) {
      return;
    }

    _matchController.text = bet.match;
    _competitionController.text = bet.competition;
    _marketController.text = bet.market;
    _oddController.text = bet.odd.toStringAsFixed(2);
    _stakeController.text = bet.stake.toStringAsFixed(2);
    _observationController.text =
        bet.observation ?? '';

    _confidence = bet.confidence.toDouble();
  }

  @override
  void dispose() {
    _matchController.dispose();
    _competitionController.dispose();
    _marketController.dispose();
    _oddController.dispose();
    _stakeController.dispose();
    _observationController.dispose();

    _competitionFocusNode.dispose();
    _marketFocusNode.dispose();

    super.dispose();
  }

  void _saveBet() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final odd = double.tryParse(
      _oddController.text
          .trim()
          .replaceAll(',', '.'),
    );

    final stake = double.tryParse(
      _stakeController.text
          .trim()
          .replaceAll(',', '.'),
    );

    if (odd == null || odd <= 1) {
      _showMessage(
        'Informe uma odd válida maior que 1.00.',
      );
      return;
    }

    if (stake == null || stake <= 0) {
      _showMessage(
        'Informe um valor de aposta válido.',
      );
      return;
    }

    final originalBet = widget.betToEdit;

    final bet = BetModel(
      id: originalBet?.id ??
          DateTime.now()
              .microsecondsSinceEpoch
              .toString(),
      match: _matchController.text.trim(),
      competition:
          _competitionController.text.trim(),
      market: _marketController.text.trim(),
      odd: odd,
      stake: stake,
      confidence: _confidence.toInt(),
      status:
          originalBet?.status ?? BetStatus.pending,
      date: originalBet?.date ?? DateTime.now(),
      observation:
          _observationController.text.trim().isEmpty
              ? null
              : _observationController.text.trim(),
      cashoutValue: originalBet?.cashoutValue,
    );

    Navigator.pop(context, bet);
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .hideCurrentSnackBar();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
      ),
    );
  }

  String? _requiredValidator(
    String? value,
    String message,
  ) {
    if (value == null || value.trim().isEmpty) {
      return message;
    }

    return null;
  }

  String? _competitionValidator(String? value) {
    final requiredError = _requiredValidator(
      value,
      'Informe o campeonato',
    );

    if (requiredError != null) {
      return requiredError;
    }

    if (!Competitions.contains(value!)) {
      return 'Selecione um campeonato da lista';
    }

    return null;
  }

  String? _marketValidator(String? value) {
    final requiredError = _requiredValidator(
      value,
      'Informe o mercado',
    );

    if (requiredError != null) {
      return requiredError;
    }

    if (!BetMarkets.contains(value!)) {
      return 'Selecione um mercado da lista';
    }

    return null;
  }

  Widget _buildAutocomplete({
    required String label,
    required String hint,
    required IconData icon,
    required TextEditingController controller,
    required FocusNode focusNode,
    required Iterable<String> Function(String text)
        optionsBuilder,
    required String? Function(String?) validator,
  }) {
    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.text,
          ),
        ),
        const SizedBox(height: 6),

        RawAutocomplete<String>(
          textEditingController: controller,
          focusNode: focusNode,
          displayStringForOption: (option) => option,
          optionsBuilder: (textEditingValue) {
            return optionsBuilder(
              textEditingValue.text,
            );
          },
          onSelected: (selection) {
            controller.text = selection;

            controller.selection =
                TextSelection.collapsed(
              offset: selection.length,
            );
          },
          fieldViewBuilder: (
            context,
            fieldController,
            fieldFocusNode,
            onFieldSubmitted,
          ) {
            return TextFormField(
              controller: fieldController,
              focusNode: fieldFocusNode,
              validator: validator,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: const TextStyle(
                  color: AppColors.subtitle,
                  fontSize: 14,
                ),
                prefixIcon: Icon(
                  icon,
                  color: AppColors.subtitle,
                  size: 20,
                ),
                suffixIcon: fieldController.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Limpar',
                        icon: const Icon(
                          Icons.close_rounded,
                          size: 20,
                        ),
                        onPressed: () {
                          fieldController.clear();
                        },
                      ),
                filled: true,
                fillColor: AppColors.card,
                contentPadding:
                    const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                border: OutlineInputBorder(
                  borderRadius:
                      BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius:
                      BorderRadius.circular(10),
                  borderSide: const BorderSide(
                    color: AppColors.border,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius:
                      BorderRadius.circular(10),
                  borderSide: const BorderSide(
                    color: AppColors.primary,
                    width: 1.5,
                  ),
                ),
                errorBorder: OutlineInputBorder(
                  borderRadius:
                      BorderRadius.circular(10),
                  borderSide: const BorderSide(
                    color: AppColors.red,
                  ),
                ),
                focusedErrorBorder:
                    OutlineInputBorder(
                  borderRadius:
                      BorderRadius.circular(10),
                  borderSide: const BorderSide(
                    color: AppColors.red,
                    width: 1.5,
                  ),
                ),
              ),
            );
          },
          optionsViewBuilder: (
            context,
            onSelected,
            options,
          ) {
            final optionsList = options.toList();

            if (optionsList.isEmpty) {
              return const SizedBox.shrink();
            }

            return Align(
              alignment: Alignment.topLeft,
              child: Material(
                elevation: 8,
                borderRadius:
                    BorderRadius.circular(12),
                color: AppColors.card,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxHeight: 280,
                  ),
                  child: SizedBox(
                    width: MediaQuery.of(context)
                            .size
                            .width -
                        32,
                    child: ListView.separated(
                      padding: EdgeInsets.zero,
                      shrinkWrap: true,
                      itemCount: optionsList.length,
                      separatorBuilder:
                          (context, index) {
                        return const Divider(
                          height: 1,
                        );
                      },
                      itemBuilder: (
                        context,
                        index,
                      ) {
                        final option =
                            optionsList[index];

                        return ListTile(
                          dense: true,
                          leading: Icon(
                            icon,
                            size: 19,
                            color: AppColors.primary,
                          ),
                          title: Text(option),
                          onTap: () {
                            onSelected(option);
                          },
                        );
                      },
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.isEditing
              ? 'Editar Aposta'
              : 'Nova Aposta',
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              GTInput(
                label: 'Confronto / Jogo',
                hint: 'Ex: Flamengo vs Vasco',
                controller: _matchController,
                prefixIcon: Icons.sports_soccer,
                validator: (value) =>
                    _requiredValidator(
                  value,
                  'Informe o jogo',
                ),
              ),
              const SizedBox(height: 16),

              _buildAutocomplete(
                label: 'Campeonato',
                hint:
                    'Ex: Brasileirão Série A...',
                icon: Icons.emoji_events_outlined,
                controller:
                    _competitionController,
                focusNode:
                    _competitionFocusNode,
                optionsBuilder:
                    Competitions.search,
                validator:
                    _competitionValidator,
              ),
              const SizedBox(height: 16),

              _buildAutocomplete(
                label: 'Mercado',
                hint:
                    'Ex: Ambas, over 2.5, DNB...',
                icon: Icons.analytics_outlined,
                controller: _marketController,
                focusNode: _marketFocusNode,
                optionsBuilder: BetMarkets.search,
                validator: _marketValidator,
              ),
              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: GTInput(
                      label: 'Odd',
                      hint: 'Ex: 1.85',
                      controller: _oddController,
                      keyboardType:
                          const TextInputType
                              .numberWithOptions(
                        decimal: true,
                      ),
                      prefixIcon:
                          Icons.show_chart,
                      validator: (value) =>
                          _requiredValidator(
                        value,
                        'Informe a odd',
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),

                  Expanded(
                    child: GTInput(
                      label: 'Valor (R\$)',
                      hint: 'Ex: 2.00',
                      controller:
                          _stakeController,
                      keyboardType:
                          const TextInputType
                              .numberWithOptions(
                        decimal: true,
                      ),
                      prefixIcon:
                          Icons.attach_money,
                      validator: (value) =>
                          _requiredValidator(
                        value,
                        'Informe o valor',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              Text(
                'Confiança: '
                '${_confidence.toInt()}/10',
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
                label:
                    _confidence.toInt().toString(),
                onChanged: (value) {
                  setState(() {
                    _confidence = value;
                  });
                },
              ),
              const SizedBox(height: 16),

              GTInput(
                label: 'Observações (Opcional)',
                hint:
                    'Ex: Time reserva, campo neutro...',
                controller:
                    _observationController,
                prefixIcon: Icons.notes,
              ),
              const SizedBox(height: 28),

              GTButton(
                text: widget.isEditing
                    ? 'Salvar Alterações'
                    : 'Salvar Aposta',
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