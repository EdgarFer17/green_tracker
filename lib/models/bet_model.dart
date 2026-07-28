import 'bet_status.dart';

class BetModel {
  final String id;
  final String match;
  final String competition;
  final String market;
  final double odd;
  final double stake;
  final int confidence;
  BetStatus status;
  final DateTime date;
  final String? observation;
  double? cashoutValue;

  BetModel({
    required this.id,
    required this.match,
    required this.competition,
    required this.market,
    required this.odd,
    required this.stake,
    required this.confidence,
    this.status = BetStatus.pending,
    required this.date,
    this.observation,
    this.cashoutValue,
  });

  /// Retorno total recebido.
  double get returnAmount {
    switch (status) {
      case BetStatus.green:
        return stake * odd;

      case BetStatus.red:
        return 0.0;

      case BetStatus.cashout:
        return cashoutValue ?? stake;

      case BetStatus.cancelled:
        return stake;

      case BetStatus.pending:
        return 0.0;
    }
  }

  /// Lucro ou prejuízo líquido.
  double get profit {
    switch (status) {
      case BetStatus.green:
        return (stake * odd) - stake;

      case BetStatus.red:
        return -stake;

      case BetStatus.cashout:
        return (cashoutValue ?? stake) - stake;

      case BetStatus.cancelled:
      case BetStatus.pending:
        return 0.0;
    }
  }

  /// Converte o objeto para um formato aceito pelo SQLite.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'match_name': match,
      'competition': competition,
      'market': market,
      'odd': odd,
      'stake': stake,
      'confidence': confidence,
      'status': status.name,
      'date': date.toIso8601String(),
      'observation': observation,
      'cashout_value': cashoutValue,
    };
  }

  /// Converte uma linha do SQLite novamente em BetModel.
  factory BetModel.fromMap(Map<String, dynamic> map) {
    return BetModel(
      id: map['id'] as String,
      match: map['match_name'] as String,
      competition: map['competition'] as String,
      market: map['market'] as String,
      odd: (map['odd'] as num).toDouble(),
      stake: (map['stake'] as num).toDouble(),
      confidence: map['confidence'] as int,
      status: _statusFromString(map['status'] as String?),
      date: DateTime.parse(map['date'] as String),
      observation: map['observation'] as String?,
      cashoutValue: (map['cashout_value'] as num?)?.toDouble(),
    );
  }

  /// Cria uma nova versão da aposta alterando apenas alguns campos.
  BetModel copyWith({
    String? id,
    String? match,
    String? competition,
    String? market,
    double? odd,
    double? stake,
    int? confidence,
    BetStatus? status,
    DateTime? date,
    String? observation,
    double? cashoutValue,
    bool removeObservation = false,
    bool removeCashoutValue = false,
  }) {
    return BetModel(
      id: id ?? this.id,
      match: match ?? this.match,
      competition: competition ?? this.competition,
      market: market ?? this.market,
      odd: odd ?? this.odd,
      stake: stake ?? this.stake,
      confidence: confidence ?? this.confidence,
      status: status ?? this.status,
      date: date ?? this.date,
      observation:
          removeObservation ? null : observation ?? this.observation,
      cashoutValue:
          removeCashoutValue ? null : cashoutValue ?? this.cashoutValue,
    );
  }

  static BetStatus _statusFromString(String? value) {
    return BetStatus.values.firstWhere(
      (status) => status.name == value,
      orElse: () => BetStatus.pending,
    );
  }
}