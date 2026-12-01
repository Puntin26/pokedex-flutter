import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex/app/home_shell.dart';
import 'package:pokedex/app/theme.dart';
import 'package:pokedex/app/theme_menu.dart';
import 'package:pokedex/app/theme_mode_controller.dart';
import 'package:pokedex/core/database/local_settings_repository.dart';
import 'package:pokedex/features/pokemon/presentation/pokemon_card.dart';

import 'support/app_harness.dart';
import 'support/home_navigation.dart';

/// Relacion de contraste WCAG 2.1 entre dos colores opacos.
double contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final (light, dark) = la > lb ? (la, lb) : (lb, la);
  return (light + 0.05) / (dark + 0.05);
}

const typeNames = [
  'normal', 'fire', 'water', 'electric', 'grass', 'ice', 'fighting', //
  'poison', 'ground', 'flying', 'psychic', 'bug', 'rock', 'ghost', //
  'dragon', 'dark', 'steel', 'fairy', 'tipo-nuevo',
];

void main() {
  group('Contraste AA (RNF-ACC-02)', () {
    for (final brightness in Brightness.values) {
      test('Chips de tipo en tema ${brightness.name}: al menos 4.5:1', () {
        for (final type in typeNames) {
          final scheme = typeColorScheme(type, brightness);
          expect(
            contrast(scheme.onPrimaryContainer, scheme.primaryContainer),
            greaterThanOrEqualTo(4.5),
            reason: type,
          );
        }
      });

      test('Texto principal del tema ${brightness.name}: al menos 4.5:1', () {
        final scheme = buildAppTheme(brightness).colorScheme;
        expect(
          contrast(scheme.onSurface, scheme.surface),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          contrast(scheme.onSurfaceVariant, scheme.surfaceContainerHighest),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          contrast(scheme.onPrimary, scheme.primary),
          greaterThanOrEqualTo(4.5),
        );
      });
    }
  });

  test('Un tipo desconocido usa el color de la app', () {
    expect(typeSeedColor('tipo-nuevo'), appSeedColor);
    expect(typeSeedColor('fire'), isNot(appSeedColor));
  });

  group('Tema de la app (RF-COM-06)', () {
    late AppHarness app;

    setUp(() => app = AppHarness());
    tearDown(() => app.database.close());

    Brightness brightnessOf(WidgetTester tester) =>
        Theme.of(tester.element(find.byType(HomeShell))).brightness;

    testWidgets('Sigue al sistema y el menu fija oscuro tras reiniciar', (
      tester,
    ) async {
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      await app.mount(tester);
      expect(brightnessOf(tester), Brightness.dark);

      tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
      await tester.pumpAndSettle();
      expect(brightnessOf(tester), Brightness.light);

      await openHomeMenu(tester);
      await tester.tap(find.byKey(themeMenuKey));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Oscuro'));
      await app.settle(tester);
      await tester.pumpAndSettle();
      expect(brightnessOf(tester), Brightness.dark);
      expect(
        await tester.runAsync(
          () => LocalSettingsRepository(app.database).read(themeModeSettingKey),
        ),
        'dark',
      );

      app.dispose();
      await app.mount(tester);
      await tester.pumpAndSettle();
      expect(brightnessOf(tester), Brightness.dark);
    });

    testWidgets('La tarjeta lleva el color de su tipo (RF-CAT-07)', (
      tester,
    ) async {
      await app.seed(tester, [samplePokemon(1, 'bulbasaur')]);
      await app.mount(tester);

      final card = tester.widget<Material>(
        find
            .descendant(
              of: find.byType(PokemonCard),
              matching: find.byType(Material),
            )
            .first,
      );
      expect(card.color, immersiveTypeColor('grass'));
      expect(find.text('Planta'), findsOneWidget);
    });

    testWidgets('El detalle toma el color del tipo principal', (tester) async {
      await app.seed(tester, [samplePokemon(1, 'bulbasaur')]);
      await app.mount(tester);
      await tester.tap(find.text('Bulbasaur'));
      await tester.pumpAndSettle();
      await app.settle(tester);

      // Fondo inmersivo: toda la pantalla con el verde de Planta.
      final scaffold = tester.widget<Scaffold>(find.byType(Scaffold).last);
      final background =
          scaffold.backgroundColor ??
          Theme.of(tester.element(find.byType(Scaffold).last))
              .scaffoldBackgroundColor;
      expect(background, immersiveTypeColor('grass'));
    });

    testWidgets('Modo oscuro con texto al 200 % sin desbordes', (tester) async {
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      await app.seed(tester, [samplePokemon(1, 'bulbasaur')]);
      await app.mount(tester, width: 320, height: 700, textScale: 2);

      expect(brightnessOf(tester), Brightness.dark);
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('El menu de tema ofrece las tres opciones', (tester) async {
    final app = AppHarness();
    addTearDown(app.database.close);
    await app.mount(tester);
    await openHomeMenu(tester);
    await tester.tap(find.byKey(themeMenuKey));
    await tester.pumpAndSettle();

    for (final label in ['Tema del sistema', 'Claro', 'Oscuro']) {
      expect(find.text(label), findsOneWidget);
    }
  });

  test('Detalle inmersivo: texto blanco suave legible en cada tipo (AA)', () {
    const white = Color(0xFFFFFFFF);
    for (final type in [...typeNames, null]) {
      final background = immersiveTypeColor(type);
      // Peor caso de la pantalla: blanco al 75 % sobre un velo blanco del 15 %.
      final veiled = Color.alphaBlend(
        white.withValues(alpha: 0.15),
        background,
      );
      final soft = Color.alphaBlend(white.withValues(alpha: 0.75), veiled);
      expect(contrast(soft, veiled), greaterThanOrEqualTo(4.5), reason: type);
      // Conserva el tono del tipo (solo se oscurece).
      if (type != null) {
        expect(
          (HSLColor.fromColor(background).hue -
                  HSLColor.fromColor(typeSeedColor(type)).hue)
              .abs(),
          // Redondeo a 8 bits por canal: el tono se mueve apenas.
          lessThan(3),
          reason: type,
        );
      }
    }
  });
}
