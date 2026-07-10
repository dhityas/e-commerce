import 'dart:async';

import 'package:apk_marketplace_tidiart/features/auth/data/auth_local_db.dart';
import 'package:apk_marketplace_tidiart/features/auth/domain/models/auth_user.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AuthSessionNotifier extends Notifier<AuthUser?> {
  static AuthUser? _cachedUser;
  static bool _sessionHydrated = false;

  @override
  AuthUser? build() {
    ref.keepAlive();
    if (!_sessionHydrated) {
      _sessionHydrated = true;
      unawaited(_hydrateSession());
    }
    return _cachedUser;
  }

  Future<void> _hydrateSession() async {
    final user = await ref.read(authLocalDbProvider).getCurrentSessionUser();
    state = user;
    _cachedUser = user;
  }

  Future<bool> loginWithCredentials({
    required String email,
    required String password,
  }) async {
    final user = await ref
        .read(authLocalDbProvider)
        .authenticate(email: email, password: password);
    if (user == null) {
      return false;
    }
    state = user;
    _cachedUser = user;
    await ref.read(authLocalDbProvider).saveSession(user.id);
    return true;
  }

  Future<bool> registerAndLogin({
    required String name,
    required String email,
    required String password,
  }) async {
    final user = await ref
        .read(authLocalDbProvider)
        .registerUser(name: name, email: email, password: password);
    if (user == null) {
      return false;
    }

    state = user;
    _cachedUser = user;
    await ref.read(authLocalDbProvider).saveSession(user.id);
    return true;
  }

  Future<void> logout() async {
    state = null;
    _cachedUser = null;
    await ref.read(authLocalDbProvider).clearSession();
  }
}

final authSessionProvider = NotifierProvider<AuthSessionNotifier, AuthUser?>(
  AuthSessionNotifier.new,
);
