import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'tables/bankroll_movement_table.dart';
import 'tables/bet_table.dart';
import 'tables/user_profile_table.dart';

class DatabaseHelper {
  DatabaseHelper._();

  static final DatabaseHelper instance = DatabaseHelper._();

  static const String _databaseName = 'green_tracker.db';
  static const int _databaseVersion = 3;

  Database? _database;

  /// Retorna a instância aberta do banco.
  ///
  /// Na primeira chamada, o banco será criado.
  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    _database = await _initializeDatabase();
    return _database!;
  }

  Future<Database> _initializeDatabase() async {
    final databaseDirectory = await getDatabasesPath();

    final databasePath = join(
      databaseDirectory,
      _databaseName,
    );

    return openDatabase(
      databasePath,
      version: _databaseVersion,
      onConfigure: _onConfigure,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  /// Executado antes da criação ou abertura do banco.
  Future<void> _onConfigure(Database database) async {
    await database.execute('PRAGMA foreign_keys = ON');
  }

  /// Executado somente quando o banco é criado pela primeira vez.
Future<void> _onCreate(
  Database database,
  int version,
) async {
  await database.execute(BetTable.createTable);
  await database.execute(BankrollMovementTable.createTable);
  await database.execute(
  UserProfileTable.createTable,
);
}

  /// Será usado futuramente quando alterarmos a estrutura do banco.
Future<void> _onUpgrade(
  Database database,
  int oldVersion,
  int newVersion,
) async {
  if (oldVersion < 2) {
    await database.execute(
      BankrollMovementTable.createTable,
    );
  }

  if (oldVersion < 3) {
    await database.execute(
      UserProfileTable.createTable,
    );
  }
}

  /// Fecha a conexão com o banco.
  Future<void> close() async {
    final database = _database;

    if (database == null) {
      return;
    }

    await database.close();
    _database = null;
  }
}