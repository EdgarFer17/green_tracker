import 'package:flutter/foundation.dart';

import '../models/bet_model.dart';
import '../models/bet_status.dart';
import '../models/history_filter.dart';
import '../models/history_sort.dart';
import '../repositories/bet_repository.dart';

class HistoryController extends ChangeNotifier {
  final BetRepository _repository = BetRepository.instance;

  List<BetModel> _bets = [];
  List<BetModel> _filtered = [];

  HistoryFilter _filter = HistoryFilter.all;
  HistorySort _sort = HistorySort.newest;

  String _lastSearch = '';

  List<BetModel> get bets => List.unmodifiable(_filtered);

  HistoryFilter get filter => _filter;

  HistorySort get sort => _sort;

  int get totalBets => _bets.length;

  int get greens =>
      _bets.where((bet) => bet.status == BetStatus.green).length;

  double get totalProfit =>
      _bets.fold<double>(0, (sum, bet) => sum + bet.profit);

  Future<void> load() async {
    _bets = await _repository.getAll();
    _applyFilters();
  }

  Future<void> removeBet(String id) async {
    await _repository.remove(id);

    _bets.removeWhere((bet) => bet.id == id);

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

  void setSort(HistorySort sort) {
    _sort = sort;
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
      result = result.where(
        (bet) =>
            bet.match.toLowerCase().contains(query) ||
            bet.market.toLowerCase().contains(query) ||
            bet.competition.toLowerCase().contains(query),
      );
    }

    final sorted = result.toList();

    switch (_sort) {
      case HistorySort.newest:
        sorted.sort(
          (a, b) => b.date.compareTo(a.date),
        );
        break;

      case HistorySort.oldest:
        sorted.sort(
          (a, b) => a.date.compareTo(b.date),
        );
        break;

      case HistorySort.highestOdd:
        sorted.sort(
          (a, b) => b.odd.compareTo(a.odd),
        );
        break;

      case HistorySort.lowestOdd:
        sorted.sort(
          (a, b) => a.odd.compareTo(b.odd),
        );
        break;

      case HistorySort.highestProfit:
        sorted.sort(
          (a, b) => b.profit.compareTo(a.profit),
        );
        break;
    }

    _filtered = sorted;

    notifyListeners();
  }
}