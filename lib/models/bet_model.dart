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
  double? cashoutValue; // Valor recebido no encerramento (se houver cashout)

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

  // Retorno total em R$ dependendo do status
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

  // Lucro/Prejuízo real calculado automaticamente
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
}