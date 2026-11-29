import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'settings_provider.dart';

const themeModeSettingKey = 'app.theme';

/// Claro, oscuro o el del sistema; se guarda en app_setting (RF-COM-06).
class ThemeModeController extends AsyncNotifier<ThemeMode> {
  @override
  Future<ThemeMode> build() async {
    final saved = await ref
        .watch(settingsRepositoryProvider)
        .read(themeModeSettingKey);
    return ThemeMode.values.asNameMap()[saved] ?? ThemeMode.system;
  }

  Future<void> select(ThemeMode mode) async {
    state = AsyncData(mode);
    await ref
        .read(settingsRepositoryProvider)
        .write(themeModeSettingKey, mode.name);
  }
}

final themeModeControllerProvider =
    AsyncNotifierProvider<ThemeModeController, ThemeMode>(
      ThemeModeController.new,
      retry: (retryCount, error) => null,
    );
