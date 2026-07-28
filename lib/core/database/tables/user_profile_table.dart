class UserProfileTable {
  UserProfileTable._();

  static const String tableName = 'user_profile';

  static const String id = 'id';
  static const String name = 'name';
  static const String email = 'email';
  static const String createdAt = 'created_at';
  static const String updatedAt = 'updated_at';

  static const String createTable = '''
    CREATE TABLE $tableName (
      $id TEXT PRIMARY KEY,
      $name TEXT NOT NULL,
      $email TEXT,
      $createdAt TEXT NOT NULL,
      $updatedAt TEXT NOT NULL
    )
  ''';
}