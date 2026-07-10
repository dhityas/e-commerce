import 'package:apk_marketplace_tidiart/core/database/app_database.dart';
import 'package:apk_marketplace_tidiart/features/auth/domain/models/auth_user.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';

class AuthLocalDb {
  const AuthLocalDb(this._appDatabase);

  final AppDatabase _appDatabase;

  Future<AuthUser?> getCurrentSessionUser() async {
    final db = await _appDatabase.database;
    final sessionRows = await db.query(
      'auth_session',
      columns: ['user_id'],
      limit: 1,
    );
    if (sessionRows.isEmpty) {
      return null;
    }

    final userId = sessionRows.first['user_id'] as int;
    final users = await db.query(
      'users',
      columns: ['id', 'name', 'email'],
      where: 'id = ?',
      whereArgs: [userId],
      limit: 1,
    );
    if (users.isEmpty) {
      return null;
    }
    return _mapUser(users.first);
  }

  Future<AuthUser?> authenticate({
    required String email,
    required String password,
  }) async {
    final db = await _appDatabase.database;
    final normalizedEmail = email.trim().toLowerCase();
    final users = await db.query(
      'users',
      columns: ['id', 'name', 'email'],
      where: 'email = ? AND password = ?',
      whereArgs: [normalizedEmail, password],
      limit: 1,
    );
    if (users.isEmpty) {
      return null;
    }
    return _mapUser(users.first);
  }

  Future<AuthUser?> registerUser({
    required String name,
    required String email,
    required String password,
  }) async {
    final db = await _appDatabase.database;
    final normalizedEmail = email.trim().toLowerCase();

    try {
      final userId = await db.insert('users', {
        'name': name,
        'email': normalizedEmail,
        'password': password,
        'created_at': DateTime.now().toIso8601String(),
      });
      return AuthUser(id: userId, name: name, email: normalizedEmail);
    } on DatabaseException catch (error) {
      if (error.isUniqueConstraintError()) {
        return null;
      }
      rethrow;
    }
  }

  Future<void> saveSession(int userId) async {
    final db = await _appDatabase.database;
    await db.insert('auth_session', {
      'id': 1,
      'user_id': userId,
      'logged_in_at': DateTime.now().toIso8601String(),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> clearSession() async {
    final db = await _appDatabase.database;
    await db.delete('auth_session');
  }

  AuthUser _mapUser(Map<String, Object?> row) {
    return AuthUser(
      id: row['id'] as int,
      name: row['name'] as String,
      email: row['email'] as String,
    );
  }
}

final authLocalDbProvider = Provider<AuthLocalDb>((ref) {
  final appDb = ref.watch(appDatabaseProvider);
  return AuthLocalDb(appDb);
});
