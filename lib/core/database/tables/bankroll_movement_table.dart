class BankrollMovementTable {
  BankrollMovementTable._();

  static const String tableName = 'bankroll_movements';

  static const String id = 'id';
  static const String date = 'date';
  static const String type = 'type';
  static const String amount = 'amount';
  static const String description = 'description';

  static const String createTable = '''
    CREATE TABLE $tableName (
      $id TEXT PRIMARY KEY,
      $date TEXT NOT NULL,
      $type TEXT NOT NULL,
      $amount REAL NOT NULL,
      $description TEXT NOT NULL
    )
  ''';
}