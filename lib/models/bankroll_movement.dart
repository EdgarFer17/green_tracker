import 'movement_type.dart';

class BankrollMovement {
  final String id;
  final DateTime date;
  final MovementType type;
  final double amount;
  final String description;

  const BankrollMovement({
    required this.id,
    required this.date,
    required this.type,
    required this.amount,
    required this.description,
  });

  bool get isIncome {
    return type == MovementType.deposit ||
        type == MovementType.bonus ||
        type == MovementType.casino ||
        type == MovementType.freebet ||
        (type == MovementType.adjustment && amount >= 0);
  }

  bool get isExpense {
    return type == MovementType.withdrawal ||
        (type == MovementType.adjustment && amount < 0);
  }

  /// Valor com sinal para os cálculos da banca.
  ///
  /// Depósito de R$50 = +50
  /// Saque de R$20 = -20
  double get signedAmount {
    if (type == MovementType.withdrawal) {
      return -amount.abs();
    }

    return amount;
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'type': type.name,
      'amount': amount,
      'description': description,
    };
  }

  factory BankrollMovement.fromMap(Map<String, dynamic> map) {
    return BankrollMovement(
      id: map['id'] as String,
      date: DateTime.parse(map['date'] as String),
      type: _typeFromString(map['type'] as String?),
      amount: (map['amount'] as num).toDouble(),
      description: map['description'] as String,
    );
  }

  BankrollMovement copyWith({
    String? id,
    DateTime? date,
    MovementType? type,
    double? amount,
    String? description,
  }) {
    return BankrollMovement(
      id: id ?? this.id,
      date: date ?? this.date,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      description: description ?? this.description,
    );
  }

  static MovementType _typeFromString(String? value) {
    return MovementType.values.firstWhere(
      (type) => type.name == value,
      orElse: () => MovementType.adjustment,
    );
  }
}