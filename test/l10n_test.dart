import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex/app/connection_indicator.dart';
import 'package:pokedex/app/home_shell.dart';
import 'package:pokedex/app/language_menu.dart';
import 'package:pokedex/app/locale_controller.dart';
import 'package:pokedex/core/database/local_settings_repository.dart';
import 'package:pokedex/core/domain/sync_failure.dart';
import 'package:pokedex/l10n/app_localizations_en.dart';
import 'package:pokedex/l10n/app_localizations_es.dart';
import 'package:pokedex/l10n/l10n.dart';

import 'support/app_harness.dart';
import 'support/home_navigation.dart';

Set<String> arbKeys(String locale) {
  final json = jsonDecode(
    File('lib/l10n/app_$locale.arb').readAsStringSync(),
  ) as Map<String, dynamic>;
  return json.keys.where((key) => !key.startsWith('@')).toSet();
}

void main() {
  test('es y en tienen exactamente las mismas claves (RF-TRV-06)', () {
    expect(arbKeys('en'), arbKeys('es'));
  });

  test(
    'Los idiomas soportados son los de los ARB, con espanol de respaldo',
    () {
      expect(
        appSupportedLocales.toSet(),
        AppLocalizations.supportedLocales.toSet(),
      );
      expect(appSupportedLocales.first, const Locale('es'));
    },
  );

  test('Cada tipo de fallo tiene un mensaje propio en ambos idiomas', () {
    for (final l10n in <AppLocalizations>[
      AppLocalizationsEs(),
      AppLocalizationsEn(),
    ]) {
      final messages = {
        for (final kind in SyncFailureKind.values)
          kind: failureMessage(l10n, SyncFailure(kind, 'detalle interno')),
      };
      // graphql e invalidResponse comparten texto: para el usuario es lo mismo.
      expect(
        messages.values.toSet(),
        hasLength(SyncFailureKind.values.length - 1),
      );
      expect(messages.values, everyElement(isNot(contains('detalle interno'))));
      expect(failureMessage(l10n, StateError('x')), l10n.failureUnknown);
    }
  });

  test('Los tipos se traducen y uno desconocido conserva su nombre', () {
    expect(AppLocalizationsEs().typeName('grass'), 'Planta');
    expect(AppLocalizationsEn().typeName('grass'), 'Grass');
    expect(AppLocalizationsEs().typeName('nuevo-tipo'), 'nuevo-tipo');
  });

  group('Idioma de la app', () {
    late AppHarness app;

    setUp(() => app = AppHarness());
    tearDown(() => app.database.close());

    // "Pokémon" se escribe igual en ambos idiomas: se mira "Favoritos".
    // Si el menu ya estaba abierto (tras cambiar idioma) se deja abierto.
    Future<void> expectNav(WidgetTester tester, String label) async {
      final wasOpen = find.byType(HomeDrawer).evaluate().isNotEmpty;
      if (!wasOpen) await openHomeMenu(tester);
      expect(drawerItem(label), findsOneWidget);
      if (!wasOpen) {
        await closeHomeMenu(tester);
      }
    }

    testWidgets('Con el dispositivo en ingles, toda la app esta en ingles', (
      tester,
    ) async {
      await app.mount(tester, locale: const Locale('en'));

      await expectNav(tester, 'Favorites');
      expect(find.text('No Pokémon saved yet.'), findsOneWidget);
      expect(find.text('Offline'), findsOneWidget);
      // El detalle del indicador esta en su hoja.
      await tester.tap(find.byType(ConnectionIndicator).hitTestable());
      await tester.pumpAndSettle();
      expect(find.text('Connection status'), findsOneWidget);
      expect(find.text('No saved data'), findsOneWidget);
    });

    testWidgets('Un idioma sin traduccion usa espanol', (tester) async {
      await app.mount(tester, locale: const Locale('fr'));

      await expectNav(tester, 'Favoritos');
    });

    testWidgets('El menu cambia el idioma y se conserva tras reiniciar', (
      tester,
    ) async {
      await app.mount(tester);
      await expectNav(tester, 'Favoritos');

      await openHomeMenu(tester);
      await tester.tap(find.byKey(languageMenuKey));
      await tester.pumpAndSettle();
      await tester.tap(find.text('English'));
      await app.settle(tester);

      await expectNav(tester, 'Favorites');
      expect(find.byTooltip('Language'), findsOneWidget);
      final saved = await tester.runAsync(
        () => LocalSettingsRepository(app.database).read(localeSettingKey),
      );
      expect(saved, 'en');
      await closeHomeMenu(tester);

      // Reinicio: nuevo alcance sobre la misma base, dispositivo en espanol.
      app.dispose();
      await app.mount(tester);
      await expectNav(tester, 'Favorites');

      await openHomeMenu(tester);
      await tester.tap(find.byKey(languageMenuKey));
      await tester.pumpAndSettle();
      await tester.tap(find.text('System language'));
      await app.settle(tester);
      await expectNav(tester, 'Favoritos');
    });
  });
}
