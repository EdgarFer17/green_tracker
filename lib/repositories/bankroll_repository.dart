import 'package:sqflite/sqflite.dart';

import '../core/database/database_helper.dart';
import '../core/database/tables/bankroll_movement_table.dart';
import '../models/bankroll_movement.dart';

class BankrollRepository {
  BankrollRepository._();

  static final BankrollRepository instance =
      BankrollRepository._();

  final DatabaseHelper _databaseHelper =
      DatabaseHelper.instance;

  Future<List<BankrollMovement>> getAll() async {
    final Database database =
        await _databaseHelper.database;

    final result = await database.query(
      BankrollMovementTable.tableName,
      orderBy: '${BankrollMovementTable.date} DESC',
    );

    return result
        .map(BankrollMovement.fromMap)
        .toList();
  }

  Future<BankrollMovement?> getById(
    String id,
  ) async {
    final Database database =
        await _databaseHelper.database;

    final result = await database.query(
      BankrollMovementTable.tableName,
      where: '${BankrollMovementTable.id} = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (result.isEmpty) {
      return null;
    }

    return BankrollMovement.fromMap(result.first);
  }

  Future<void> add(
    BankrollMovement movement,
  ) async {
    final Database database =
        await _databaseHelper.database;

    await database.insert(
      BankrollMovementTable.tableName,
      movement.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> update(
    BankrollMovement movement,
  ) async {
    final Database database =
        await _databaseHelper.database;

    await database.update(
      BankrollMovementTable.tableName,
      movement.toMap(),
      where: '${BankrollMovementTable.id} = ?',
      whereArgs: [movement.id],
    );
  }

  Future<void> remove(
    String id,
  ) async {
    final Database database =
        await _databaseHelper.database;

    await database.delete(
      BankrollMovementTable.tableName,
      where: '${BankrollMovementTable.id} = ?',
      whereArgs: [id],
    );
  }

  Future<void> clear() async {
    final Database database =
        await _databaseHelper.database;

    await database.delete(
      BankrollMovementTable.tableName,
    );
  }
}