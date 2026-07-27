import 'bet_status.dart';

class BetModel {
  final String id;
  final String match;       
  final String competition; 
  final String market;     
  final double odd;         
  final double stake;     
  final int confidence;    
  final BetStatus status;
  final DateTime date;
  final String? observation;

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
  });

  double get returnAmount => status == BetStatus.green ? stake * odd : 0.0;

  double get profit {
    if (status == BetStatus.green) return (stake * odd) - stake;
    if (status == BetStatus.red) return -stake;
    return 0.0;
  }
}