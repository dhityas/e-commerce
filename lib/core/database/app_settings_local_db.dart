import 'package:apk_marketplace_tidiart/core/database/app_database.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';

class AppSettingsLocalDb {
  const AppSettingsLocalDb(this._appDatabase);

  final AppDatabase _appDatabase;

  Future<bool?> getBool(String key) async {
    final db = await _appDatabase.database;
    final rows = await db.query(
      'app_settings',
      columns: ['value'],
      where: 'key = ?',
      whereArgs: [key],
      limit: 1,
    );

    if (rows.isEmpty) {
      return null;
    }
    final rawValue = rows.first['value'] as String;
    return rawValue == '1' || rawValue.toLowerCase() == 'true';
  }

  Future<void> setBool({required String key, required bool value}) async {
    final db = await _appDatabase.database;
    await db.insert('app_settings', {
      'key': key,
      'value': value ? '1' : '0',
      'updated_at': DateTime.now().toIso8601String(),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }
}

final appSettingsLocalDbProvider = Provider<AppSettingsLocalDb>((ref) {
  final appDatabase = ref.watch(appDatabaseProvider);
  return AppSettingsLocalDb(appDatabase);
});
