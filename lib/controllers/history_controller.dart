import 'package:flutter/foundation.dart';

import '../models/bet_model.dart';
import '../models/bet_status.dart';
import '../models/history_filter.dart';
import '../repositories/bet_repository.dart';

class HistoryController extends ChangeNotifier {
  final BetRepository _repository = BetRepository.instance;

  List<BetModel> _bets = [];
  List<BetModel> _filtered = [];

  HistoryFilter _filter = HistoryFilter.all;
  String _lastSearch = '';

  List<BetModel> get bets => List.unmodifiable(_filtered);

  HistoryFilter get filter => _filter;

  int get totalBets => _bets.length;

  int get greens {
    return _bets.where((bet) => bet.status == BetStatus.green).length;
  }

  double get totalProfit {
    return _bets.fold<double>(
      0,
      (total, bet) => total + bet.profit,
    );
  }

  Future<void> load() async {
    _bets = await _repository.getAll();
    _applyFilters();
  }

  void search(String text) {
    _lastSearch = text;
    _applyFilters();
  }

  void setFilter(HistoryFilter filter) {
    _filter = filter;
    _applyFilters();
  }

  void _applyFilters() {
    Iterable<BetModel> result = _bets;

    switch (_filter) {
      case HistoryFilter.green:
        result = result.where(
          (bet) => bet.status == BetStatus.green,
        );
        break;

      case HistoryFilter.red:
        result = result.where(
          (bet) => bet.status == BetStatus.red,
        );
        break;

      case HistoryFilter.pending:
        result = result.where(
          (bet) => bet.status == BetStatus.pending,
        );
        break;

      case HistoryFilter.cashout:
        result = result.where(
          (bet) => bet.status == BetStatus.cashout,
        );
        break;

      case HistoryFilter.cancelled:
        result = result.where(
          (bet) => bet.status == BetStatus.cancelled,
        );
        break;

      case HistoryFilter.all:
        break;
    }

    final query = _lastSearch.trim().toLowerCase();

    if (query.isNotEmpty) {
      result = result.where((bet) {
        return bet.match.toLowerCase().contains(query) ||
            bet.market.toLowerCase().contains(query) ||
            bet.competition.toLowerCase().contains(query);
      });
    }

    _filtered = result.toList();

    notifyListeners();
  }
}