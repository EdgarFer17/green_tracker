import '../models/app_insight.dart';
import '../models/bet_model.dart';
import '../models/bet_status.dart';

class InsightsService {
  final List<BetModel> bets;

  const InsightsService(this.bets);

  List<AppInsight> generate() {
    if (bets.isEmpty) {
      return [];
    }

    final List<AppInsight> insights = [];

    insights.addAll(_greenSequence());
    insights.addAll(_confidenceInsights());
    insights.addAll(_competitionInsights());
    insights.addAll(_marketInsights());
    insights.addAll(_oddInsights());

    return insights;
  }

  // ===============================
  // Sequência atual de greens
  // ===============================

  List<AppInsight> _greenSequence() {
    var greens = 0;

    // Como a lista está ordenada da mais recente para a mais antiga,
    // percorremos na ordem normal.
    for (final bet in bets) {
      if (bet.status == BetStatus.pending ||
          bet.status == BetStatus.cancelled) {
        continue;
      }

      if (bet.status == BetStatus.green) {
        greens++;
      } else {
        break;
      }
    }

    if (greens < 3) {
      return [];
    }

    return [
      AppInsight(
        title: 'Sequência positiva',
        message:
            'Você está em uma sequência de $greens greens consecutivos.',
        type: InsightType.success,
      ),
    ];
  }

  // ===============================
  // Confiança média
  // ===============================

  List<AppInsight> _confidenceInsights() {
    final averageConfidence =
        bets.fold<double>(
          0,
          (total, bet) => total + bet.confidence,
        ) /
        bets.length;

    if (averageConfidence < 8) {
      return [];
    }

    return [
      AppInsight(
        title: 'Alta confiança',
        message:
            'Sua confiança média nas apostas é '
            '${averageConfidence.toStringAsFixed(1)}/10.',
        type: InsightType.info,
      ),
    ];
  }

  // ===============================
  // Campeonato mais utilizado
  // ===============================

  List<AppInsight> _competitionInsights() {
    final Map<String, int> competitions = {};

    for (final bet in bets) {
      competitions.update(
        bet.competition,
        (amount) => amount + 1,
        ifAbsent: () => 1,
      );
    }

    final mostUsedCompetition = competitions.entries.reduce(
      (current, next) =>
          current.value >= next.value ? current : next,
    );

    return [
      AppInsight(
        title: 'Campeonato mais utilizado',
        message:
            'Você aposta mais em ${mostUsedCompetition.key} '
            '(${mostUsedCompetition.value} apostas).',
        type: InsightType.info,
      ),
    ];
  }

  // ===============================
  // Mercado mais utilizado
  // ===============================

  List<AppInsight> _marketInsights() {
    final Map<String, int> markets = {};

    for (final bet in bets) {
      markets.update(
        bet.market,
        (amount) => amount + 1,
        ifAbsent: () => 1,
      );
    }

    final mostUsedMarket = markets.entries.reduce(
      (current, next) =>
          current.value >= next.value ? current : next,
    );

    return [
      AppInsight(
        title: 'Mercado mais utilizado',
        message:
            'Seu mercado mais utilizado é '
            '"${mostUsedMarket.key}".',
        type: InsightType.info,
      ),
    ];
  }

  // ===============================
  // Odd média
  // ===============================

  List<AppInsight> _oddInsights() {
    final averageOdd =
        bets.fold<double>(
          0,
          (total, bet) => total + bet.odd,
        ) /
        bets.length;

    return [
      AppInsight(
        title: 'Odd média',
        message:
            'Sua odd média é ${averageOdd.toStringAsFixed(2)}.',
        type: InsightType.info,
      ),
    ];
  }
}