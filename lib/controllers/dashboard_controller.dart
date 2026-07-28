import 'package:flutter/foundation.dart';

import '../models/app_insight.dart';
import '../models/bet_model.dart';
import '../repositories/bet_repository.dart';
import '../services/insights_service.dart';

class DashboardController extends ChangeNotifier {
  final BetRepository _repository = BetRepository.instance;

  List<BetModel> _bets = [];

  bool _isLoading = false;

  String? _errorMessage;

  List<BetModel> get bets => List.unmodifiable(_bets);

  bool get isLoading => _isLoading;

  String? get errorMessage => _errorMessage;

  List<AppInsight> get insights {
    return InsightsService(_bets).generate();
  }

  /// Carrega as apostas salvas no SQLite.
  Future<void> loadBets() async {
    _setLoading(true);

    try {
      _errorMessage = null;

      _bets = await _repository.getAll();
    } catch (error, stackTrace) {
      _errorMessage = 'Não foi possível carregar as apostas.';

      debugPrint('Erro ao carregar apostas: $error');
      debugPrintStack(stackTrace: stackTrace);
    } finally {
      _setLoading(false);
    }
  }

  /// Salva uma nova aposta.
  Future<bool> addBet(BetModel bet) async {
    try {
      _errorMessage = null;

      await _repository.add(bet);

      // Insere no início para aparecer como aposta mais recente.
      _bets.insert(0, bet);

      notifyListeners();

      return true;
    } catch (error, stackTrace) {
      _errorMessage = 'Não foi possível salvar a aposta.';

      debugPrint('Erro ao salvar aposta: $error');
      debugPrintStack(stackTrace: stackTrace);

      notifyListeners();

      return false;
    }
  }

  /// Atualiza uma aposta.
  Future<bool> updateBet(BetModel bet) async {
    try {
      _errorMessage = null;

      await _repository.update(bet);

      final index = _bets.indexWhere(
        (currentBet) => currentBet.id == bet.id,
      );

      if (index != -1) {
        _bets[index] = bet;
      }

      notifyListeners();

      return true;
    } catch (error, stackTrace) {
      _errorMessage = 'Não foi possível atualizar a aposta.';

      debugPrint('Erro ao atualizar aposta: $error');
      debugPrintStack(stackTrace: stackTrace);

      notifyListeners();

      return false;
    }
  }

  /// Exclui uma aposta.
  Future<bool> removeBet(String id) async {
    try {
      _errorMessage = null;

      await _repository.remove(id);

      _bets.removeWhere(
        (bet) => bet.id == id,
      );

      notifyListeners();

      return true;
    } catch (error, stackTrace) {
      _errorMessage = 'Não foi possível excluir a aposta.';

      debugPrint('Erro ao excluir aposta: $error');
      debugPrintStack(stackTrace: stackTrace);

      notifyListeners();

      return false;
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}