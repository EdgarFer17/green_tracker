import '../core/database/database_helper.dart';
import '../core/database/tables/user_profile_table.dart';
import '../models/user_profile.dart';

class UserProfileRepository {
  UserProfileRepository._();

  static final instance = UserProfileRepository._();

  Future<UserProfile?> getProfile() async {
    final db = await DatabaseHelper.instance.database;

    final result = await db.query(
      UserProfileTable.tableName,
      limit: 1,
    );

    if (result.isEmpty) {
      return null;
    }

    return UserProfile.fromMap(result.first);
  }

  Future<void> save(UserProfile profile) async {
    final db = await DatabaseHelper.instance.database;

    await db.insert(
      UserProfileTable.tableName,
      profile.toMap(),
    );
  }

  Future<void> update(UserProfile profile) async {
    final db = await DatabaseHelper.instance.database;

    await db.update(
      UserProfileTable.tableName,
      profile.toMap(),
      where: '${UserProfileTable.id} = ?',
      whereArgs: [profile.id],
    );
  }

  Future<void> saveOrUpdate(UserProfile profile) async {
    final existing = await getProfile();

    if (existing == null) {
      await save(profile);
    } else {
      await update(profile);
    }
  }

  Future<void> delete() async {
    final db = await DatabaseHelper.instance.database;

    await db.delete(
      UserProfileTable.tableName,
    );
  }
}