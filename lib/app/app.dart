import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import 'connection_indicator.dart';
import 'home_shell.dart';
import 'locale_controller.dart';
import 'theme.dart';
import 'theme_mode_controller.dart';
import 'sync_scheduler_provider.dart';

class PokedexApp extends ConsumerWidget {
  const PokedexApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Mantiene activa la sync automatica (reconexion y periodica) en toda la app.
    ref.watch(syncSchedulerProvider);
    return MaterialApp(
      onGenerateTitle: (context) => context.l10n.appTitle,
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(Brightness.light),
      darkTheme: buildAppTheme(Brightness.dark),
      themeMode:
          ref.watch(themeModeControllerProvider).value ?? ThemeMode.system,
      // null: idioma del sistema, si es es/en; si no, el primero (espanol).
      locale: ref.watch(localeControllerProvider).value,
      supportedLocales: appSupportedLocales,
      localizationsDelegates: appLocalizationsDelegates,
      // El indicador queda fuera de las rutas para seguir visible al navegar.
      builder: (context, child) => SafeArea(
        child: Column(
          children: [
            Expanded(child: child!),
            const ConnectionIndicator(),
          ],
        ),
      ),
      home: const HomeShell(),
    );
  }
}
