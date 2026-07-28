import '../models/bankroll_movement.dart';
import '../models/bet_model.dart';
import '../models/movement_type.dart';

class BankrollService {
  final List<BetModel> bets;
  final List<BankrollMovement> movements;

  const BankrollService({
    required this.bets,
    required this.movements,
  });

  double get bettingProfit {
    return bets.fold<double>(
      0,
      (total, bet) => total + bet.profit,
    );
  }

  double get totalDeposits {
    return movements
        .where((movement) => movement.type == MovementType.deposit)
        .fold<double>(
          0,
          (total, movement) => total + movement.amount.abs(),
        );
  }

  double get totalWithdrawals {
    return movements
        .where((movement) => movement.type == MovementType.withdrawal)
        .fold<double>(
          0,
          (total, movement) => total + movement.amount.abs(),
        );
  }

  double get totalBonuses {
    return movements
        .where(
          (movement) =>
              movement.type == MovementType.bonus ||
              movement.type == MovementType.casino ||
              movement.type == MovementType.freebet,
        )
        .fold<double>(
          0,
          (total, movement) => total + movement.amount.abs(),
        );
  }

  double get totalAdjustments {
    return movements
        .where((movement) => movement.type == MovementType.adjustment)
        .fold<double>(
          0,
          (total, movement) => total + movement.amount,
        );
  }

  double get movementBalance {
    return movements.fold<double>(
      0,
      (total, movement) => total + movement.signedAmount,
    );
  }

  double get currentBankroll {
    return movementBalance + bettingProfit;
  }

  double get overallResult {
    return currentBankroll + totalWithdrawals - totalDeposits;
  }
}