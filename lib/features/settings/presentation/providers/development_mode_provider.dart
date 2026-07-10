import 'dart:async';

import 'package:apk_marketplace_tidiart/core/database/app_settings_local_db.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DevelopmentModeNotifier extends Notifier<bool> {
  static const String _settingsKey = 'development_mode_enabled';
  static bool _cachedValue = false;
  static bool _hydrated = false;

  @override
  bool build() {
    ref.keepAlive();
    if (!_hydrated) {
      _hydrated = true;
      unawaited(_hydrate());
    }
    return _cachedValue;
  }

  Future<void> _hydrate() async {
    if (!kDebugMode) {
      state = false;
      _cachedValue = false;
      return;
    }

    final stored = await ref
        .read(appSettingsLocalDbProvider)
        .getBool(_settingsKey);
    final value = stored ?? false;
    state = value;
    _cachedValue = value;
  }

  Future<void> setEnabled(bool enabled) async {
    final next = kDebugMode ? enabled : false;
    state = next;
    _cachedValue = next;
    await ref
        .read(appSettingsLocalDbProvider)
        .setBool(key: _settingsKey, value: next);
  }
}

final developmentModeProvider = NotifierProvider<DevelopmentModeNotifier, bool>(
  DevelopmentModeNotifier.new,
);

final developmentToolsEnabledProvider = Provider<bool>((ref) {
  return kDebugMode && ref.watch(developmentModeProvider);
});
