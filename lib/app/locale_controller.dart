import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'settings_provider.dart';

const localeSettingKey = 'app.locale';
const _systemLocale = 'system';

/// Idioma elegido en la app; null sigue al del sistema. Se guarda en
/// app_setting para que sobreviva al reinicio (RF-COM-05).
class LocaleController extends AsyncNotifier<Locale?> {
  @override
  Future<Locale?> build() async {
    final code = await ref
        .watch(settingsRepositoryProvider)
        .read(localeSettingKey);
    return code == null || code == _systemLocale ? null : Locale(code);
  }

  Future<void> select(Locale? locale) async {
    state = AsyncData(locale);
    await ref
        .read(settingsRepositoryProvider)
        .write(localeSettingKey, locale?.languageCode ?? _systemLocale);
  }
}

final localeControllerProvider =
    AsyncNotifierProvider<LocaleController, Locale?>(
      LocaleController.new,
      retry: (retryCount, error) => null,
    );
