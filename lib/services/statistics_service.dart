import '../models/bet_model.dart';
import '../models/bet_status.dart';
import '../models/category_profit.dart';
class StatisticsService {
  final List<BetModel> bets;

  StatisticsService(this.bets);

  // ==========================
  // QUANTIDADES
  // ==========================

  int get totalBets => bets.length;

  int get pending =>
      bets.where((e) => e.status == BetStatus.pending).length;

  int get greens =>
      bets.where((e) => e.status == BetStatus.green).length;

  int get reds =>
      bets.where((e) => e.status == BetStatus.red).length;

  int get cashouts =>
      bets.where((e) => e.status == BetStatus.cashout).length;

  int get cancelled =>
      bets.where((e) => e.status == BetStatus.cancelled).length;

  List<CategoryProfit> get profitByMarket {
  final Map<String, double> grouped = {};

  for (final bet in bets) {
    if (bet.status == BetStatus.pending ||
        bet.status == BetStatus.cancelled) {
      continue;
    }

    final market = bet.market.trim().isEmpty
        ? 'Sem mercado'
        : bet.market.trim();

    grouped.update(
      market,
      (currentProfit) => currentProfit + bet.profit,
      ifAbsent: () => bet.profit,
    );
  }

  final result = grouped.entries.map((entry) {
    return CategoryProfit(
      name: entry.key,
      profit: entry.value,
    );
  }).toList();

  result.sort(
    (first, second) =>
        second.profit.compareTo(first.profit),
  );

  return result;
}

  // ==========================
  // VALORES
  // ==========================

  double get totalStake {
    return bets.fold(
      0,
      (sum, bet) => sum + bet.stake,
    );
  }

  double get totalProfit {
    return bets.fold(
      0,
      (sum, bet) => sum + bet.profit,
    );
  }

  double get totalReturn {
    return bets.fold(
      0,
      (sum, bet) => sum + bet.returnAmount,
    );
  }

  // ==========================
  // MÉDIAS
  // ==========================

  double get averageOdd {
    if (bets.isEmpty) return 0;

    return bets.fold(
          0.0,
          (sum, bet) => sum + bet.odd,
        ) /
        bets.length;
  }

  double get averageStake {
    if (bets.isEmpty) return 0;

    return totalStake / bets.length;
  }

  double get averageConfidence {
    if (bets.isEmpty) return 0;

    return bets.fold(
          0.0,
          (sum, bet) => sum + bet.confidence,
        ) /
        bets.length;
  }

  // ==========================
  // PORCENTAGENS
  // ==========================

  double get hitRate {
    final finished =
        greens + reds + cashouts + cancelled;

    if (finished == 0) return 0;

    return (greens / finished) * 100;
  }

  double get roi {
    if (totalStake == 0) return 0;

    return (totalProfit / totalStake) * 100;
  }

  // ==========================
  // MAIORES RESULTADOS
  // ==========================

  double get biggestGreen {
    final values = bets
        .map((e) => e.profit)
        .where((e) => e > 0);

    if (values.isEmpty) return 0;

    return values.reduce((a, b) => a > b ? a : b);
  }

  double get biggestRed {
  final values = bets
      .map((bet) => bet.profit)
      .where((profit) => profit < 0);

  if (values.isEmpty) {
    return 0;
  }

  return values.reduce(
    (current, next) => current < next ? current : next,
  );
}

List<CategoryProfit> get profitByCompetition {
  final Map<String, double> grouped = {};

  for (final bet in bets) {
    if (bet.status == BetStatus.pending ||
        bet.status == BetStatus.cancelled) {
      continue;
    }

    final competition = bet.competition.trim().isEmpty
        ? 'Sem campeonato'
        : bet.competition.trim();

    grouped.update(
      competition,
      (currentProfit) => currentProfit + bet.profit,
      ifAbsent: () => bet.profit,
    );
  }

  final result = grouped.entries.map((entry) {
    return CategoryProfit(
      name: entry.key,
      profit: entry.value,
    );
  }).toList();

  result.sort(
    (first, second) =>
        second.profit.compareTo(first.profit),
  );

  return result;
}
}