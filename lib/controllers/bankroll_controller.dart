import 'package:flutter/foundation.dart';

import '../models/bankroll_movement.dart';
import '../models/movement_type.dart';
import '../repositories/bankroll_repository.dart';

class BankrollController extends ChangeNotifier {
  final BankrollRepository _repository = BankrollRepository.instance;

  List<BankrollMovement> _movements = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<BankrollMovement> get movements => List.unmodifiable(_movements);

  bool get isLoading => _isLoading;

  String? get errorMessage => _errorMessage;

  Future<void> loadMovements() async {
    _setLoading(true);

    try {
      _errorMessage = null;
      _movements = await _repository.getAll();
    } catch (error, stackTrace) {
      _errorMessage = 'Não foi possível carregar as movimentações.';

      debugPrint('Erro ao carregar movimentações: $error');
      debugPrintStack(stackTrace: stackTrace);
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> addMovement({
    required MovementType type,
    required double amount,
    required String description,
  }) async {
    try {
      _errorMessage = null;

      final movement = BankrollMovement(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        date: DateTime.now(),
        type: type,
        amount: amount,
        description: description,
      );

      await _repository.add(movement);

      _movements.insert(0, movement);

      notifyListeners();

      return true;
    } catch (error, stackTrace) {
      _errorMessage = 'Não foi possível salvar a movimentação.';

      debugPrint('Erro ao salvar movimentação: $error');
      debugPrintStack(stackTrace: stackTrace);

      notifyListeners();

      return false;
    }
  }

  Future<bool> updateMovement(
    BankrollMovement movement,
  ) async {
    try {
      _errorMessage = null;

      await _repository.update(movement);

      final index = _movements.indexWhere(
        (currentMovement) => currentMovement.id == movement.id,
      );

      if (index != -1) {
        _movements[index] = movement;
      }

      notifyListeners();

      return true;
    } catch (error, stackTrace) {
      _errorMessage = 'Não foi possível atualizar a movimentação.';

      debugPrint('Erro ao atualizar movimentação: $error');
      debugPrintStack(stackTrace: stackTrace);

      notifyListeners();

      return false;
    }
  }

  Future<bool> removeMovement(String id) async {
    try {
      _errorMessage = null;

      await _repository.remove(id);

      _movements.removeWhere(
        (movement) => movement.id == id,
      );

      notifyListeners();

      return true;
    } catch (error, stackTrace) {
      _errorMessage = 'Não foi possível excluir a movimentação.';

      debugPrint('Erro ao excluir movimentação: $error');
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