import 'package:sqflite/sqflite.dart';

import '../core/database/database_helper.dart';
import '../core/database/tables/bet_table.dart';
import '../models/bet_model.dart';

class BetRepository {
  BetRepository._();

  static final BetRepository instance = BetRepository._();

  final DatabaseHelper _databaseHelper = DatabaseHelper.instance;

  /// Busca todas as apostas salvas no SQLite.
  ///
  /// As apostas mais recentes aparecem primeiro.
  Future<List<BetModel>> getAll() async {
    final Database database = await _databaseHelper.database;

    final List<Map<String, dynamic>> result = await database.query(
      BetTable.tableName,
      orderBy: '${BetTable.date} DESC',
    );

    return result
        .map(
          (map) => BetModel.fromMap(map),
        )
        .toList();
  }

  /// Busca uma aposta pelo ID.
  Future<BetModel?> getById(String id) async {
    final Database database = await _databaseHelper.database;

    final List<Map<String, dynamic>> result = await database.query(
      BetTable.tableName,
      where: '${BetTable.id} = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (result.isEmpty) {
      return null;
    }

    return BetModel.fromMap(result.first);
  }

  /// Insere uma nova aposta.
  Future<void> add(BetModel bet) async {
    final Database database = await _databaseHelper.database;

    await database.insert(
      BetTable.tableName,
      bet.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Atualiza uma aposta existente.
  Future<void> update(BetModel bet) async {
    final Database database = await _databaseHelper.database;

    await database.update(
      BetTable.tableName,
      bet.toMap(),
      where: '${BetTable.id} = ?',
      whereArgs: [bet.id],
    );
  }

  /// Remove uma aposta pelo ID.
  Future<void> remove(String id) async {
    final Database database = await _databaseHelper.database;

    await database.delete(
      BetTable.tableName,
      where: '${BetTable.id} = ?',
      whereArgs: [id],
    );
  }

  /// Remove todas as apostas.
  ///
  /// Útil somente para testes ou para uma futura opção
  /// "Apagar todos os dados".
  Future<void> clear() async {
    final Database database = await _databaseHelper.database;

    await database.delete(
      BetTable.tableName,
    );
  }
}