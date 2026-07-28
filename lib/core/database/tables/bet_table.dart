class BetTable {
  BetTable._();

  static const String tableName = 'bets';

  static const String id = 'id';
  static const String matchName = 'match_name';
  static const String competition = 'competition';
  static const String market = 'market';
  static const String odd = 'odd';
  static const String stake = 'stake';
  static const String confidence = 'confidence';
  static const String status = 'status';
  static const String date = 'date';
  static const String observation = 'observation';
  static const String cashoutValue = 'cashout_value';

  static const String createTable = '''
    CREATE TABLE $tableName (
      $id TEXT PRIMARY KEY,
      $matchName TEXT NOT NULL,
      $competition TEXT NOT NULL,
      $market TEXT NOT NULL,
      $odd REAL NOT NULL,
      $stake REAL NOT NULL,
      $confidence INTEGER NOT NULL,
      $status TEXT NOT NULL,
      $date TEXT NOT NULL,
      $observation TEXT,
      $cashoutValue REAL
    )
  ''';
}