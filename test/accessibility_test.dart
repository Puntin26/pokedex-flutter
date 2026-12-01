import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex/app/home_shell.dart';
import 'package:pokedex/app/trivia_dependencies.dart';
import 'package:pokedex/core/database/app_database.dart';
import 'package:pokedex/core/domain/sync_failure.dart';
import 'package:pokedex/features/pokemon/data/local_pokemon_detail_repository.dart';
import 'package:pokedex/features/pokemon/data/pokemon_detail_sync_coordinator.dart';
import 'package:pokedex/features/pokemon/presentation/pokemon_card.dart';
import 'package:pokedex/features/pokemon/domain/pokemon.dart';
import 'package:pokedex/features/pokemon/presentation/responsive.dart';
import 'package:pokedex/features/trivia/domain/trivia_generator.dart';

import 'support/app_harness.dart';
import 'support/detail_response.dart';
import 'support/fake_detail_source.dart';
import 'support/home_navigation.dart';

const gen1 = Generation(id: 1, name: 'generation-i', regionName: 'kanto');

Pokemon entry(int id, String name, {String type = 'normal', int typeId = 1}) =>
    Pokemon(
      id: id,
      nationalNumber: id,
      name: name,
      imageUrl: 'https://example.com/artwork/$id.png',
      updatedAt: DateTime.utc(2026),
      types: [
        PokemonTypeSlot(
          type: PokemonType(id: typeId, name: type),
          slot: 1,
        ),
      ],
      species: PokemonSpecies(id: id, name: name, generation: gen1),
    );

/// Auditoria automatica de RNF-ACC sobre lo que hay en pantalla.
Future<void> audit(WidgetTester tester) async {
  // 48x48 dp (RNF-ACC-03).
  await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  // Todo lo tocable tiene etiqueta para el lector de pantalla (RNF-ACC-01).
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  // Contraste de texto 4.5:1 / 3:1 grande, medido en pixeles (RNF-ACC-02).
  await expectLater(tester, meetsGuideline(textContrastGuideline));
}

void useBrightness(WidgetTester tester, Brightness brightness) {
  tester.platformDispatcher.platformBrightnessTestValue = brightness;
  addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
}

void main() {
  late AppHarness app;
  late FakeDetailSource remote;

  setUp(() {
    app = AppHarness();
    remote = FakeDetailSource();
    remote.detail = (id) async => id == 133
        ? detailResponse(detailRow())
        : throw const SyncFailure(SyncFailureKind.network, 'Sin conexion.');
  });
  tearDown(() => app.database.close());

  Future<void> mount(WidgetTester tester, {double width = 800}) => app.mount(
    tester,
    online: true,
    width: width,
    height: 2400,
    detailSync: PokemonDetailSyncCoordinator(
      remote: remote,
      local: LocalPokemonDetailRepository(app.database),
      log: (_) {},
    ),
    overrides: [
      triviaGeneratorProvider.overrideWithValue(TriviaGenerator(Random(1))),
    ],
  );

  Future<void> openTab(WidgetTester tester, HomeTab tab) async {
    app.container!.read(homeTabProvider.notifier).select(tab);
    await tester.pumpAndSettle();
    await app.settle(tester);
  }

  Future<void> seedTrivia(WidgetTester tester) async {
    final items = [for (var id = 1; id <= 20; id++) entry(id, 'pokemon-$id')];
    await app.seed(tester, items);
    await tester.runAsync(() async {
      for (final item in items) {
        await app.database
            .into(app.database.imageCacheEntries)
            .insert(
              ImageCacheEntriesCompanion.insert(
                url: item.imageUrl!,
                localPath: 'imagen-${item.id}',
                sizeBytes: 10,
                createdAt: DateTime.utc(2026),
                lastAccessedAt: DateTime.utc(2026),
              ),
            );
      }
    });
  }

  for (final brightness in Brightness.values) {
    group('Tema ${brightness.name}', () {
      testWidgets('Catalogo con datos', (tester) async {
        useBrightness(tester, brightness);
        final semantics = tester.ensureSemantics();
        await app.seed(tester, [
          entry(1, 'bulbasaur', type: 'grass', typeId: 12),
          entry(4, 'charmander', type: 'fire', typeId: 10),
          entry(25, 'pikachu', type: 'electric', typeId: 13),
        ]);
        await mount(tester);
        await audit(tester);
        semantics.dispose();
      });

      testWidgets('Menu lateral abierto', (tester) async {
        useBrightness(tester, brightness);
        final semantics = tester.ensureSemantics();
        await mount(tester);
        await openHomeMenu(tester);
        await audit(tester);
        semantics.dispose();
      });

      testWidgets('Favoritos vacio', (tester) async {
        useBrightness(tester, brightness);
        final semantics = tester.ensureSemantics();
        await mount(tester);
        await openTab(tester, HomeTab.favorites);
        await audit(tester);
        semantics.dispose();
      });

      testWidgets('Trivia: inicio y pregunta', (tester) async {
        useBrightness(tester, brightness);
        final semantics = tester.ensureSemantics();
        await seedTrivia(tester);
        await mount(tester);
        await openTab(tester, HomeTab.trivia);
        await audit(tester);
        await tester.tap(find.text('Jugar'));
        await app.settle(tester);
        await audit(tester);
        // Respondida: marcas de correcta/incorrecta y boton Siguiente.
        await tester.tap(find.byType(OutlinedButton).first);
        await tester.pump();
        await audit(tester);
        semantics.dispose();
      });

      testWidgets('Detalle completo', (tester) async {
        useBrightness(tester, brightness);
        final semantics = tester.ensureSemantics();
        await app.seed(tester, [entry(133, 'eevee')]);
        await mount(tester);
        await tester.tap(find.text('Eevee'));
        await tester.pumpAndSettle();
        await app.settle(tester);
        await tester.pumpAndSettle();
        await audit(tester);
        await tester.tap(find.byTooltip('Crear Pokémon Card'));
        await tester.pumpAndSettle();
        await audit(tester);
        semantics.dispose();
      });

      testWidgets('Favoritos con un Pokemon', (tester) async {
        useBrightness(tester, brightness);
        final semantics = tester.ensureSemantics();
        await app.seed(tester, [entry(1, 'bulbasaur', type: 'grass')]);
        await mount(tester);
        await tester.tap(find.byTooltip('Agregar bulbasaur a favoritos'));
        await app.settle(tester);
        await openTab(tester, HomeTab.favorites);
        await audit(tester);
        semantics.dispose();
      });
    });
  }

  testWidgets('Texto al 200 % en pantalla estrecha: todas las pantallas '
      'principales sin desbordes (RNF-ACC-04)', (tester) async {
    await seedTrivia(tester);
    await app.seed(tester, [entry(133, 'eevee')]);
    await app.mount(
      tester,
      online: true,
      width: 360,
      height: 760,
      textScale: 2,
      detailSync: PokemonDetailSyncCoordinator(
        remote: remote,
        local: LocalPokemonDetailRepository(app.database),
        log: (_) {},
      ),
      overrides: [
        triviaGeneratorProvider.overrideWithValue(TriviaGenerator(Random(1))),
      ],
    );
    expect(tester.takeException(), isNull);

    for (final tab in [HomeTab.favorites, HomeTab.trivia]) {
      await openTab(tester, tab);
      expect(tester.takeException(), isNull, reason: tab.name);
    }
    // El menu lateral tambien cabe al 200 %.
    await openHomeMenu(tester);
    expect(tester.takeException(), isNull, reason: 'menu');
    await closeHomeMenu(tester);
    await tester.ensureVisible(find.text('Jugar'));
    await tester.tap(find.text('Jugar'));
    await app.settle(tester);
    expect(find.textContaining('Pregunta 1'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await openTab(tester, HomeTab.catalog);
    // La trivia tambien puede mostrar "Eevee": se busca la tarjeta.
    final eevee = find.descendant(
      of: find.byType(PokemonCard),
      matching: find.text('Eevee'),
    );
    await tester.scrollUntilVisible(
      eevee,
      300,
      // La primera es la lista; el buscador dentro de ella trae otra.
      scrollable: find
          .descendant(
            of: find.byType(ResponsiveCardList),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.tap(eevee);
    await tester.pumpAndSettle();
    await app.settle(tester);
    expect(tester.takeException(), isNull);
  });

  group('La auditoria detecta fallas (control)', () {
    testWidgets('Un boton de 20x20 sin etiqueta no pasa', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        MaterialApp(
          home: Center(
            child: SizedBox.square(
              dimension: 20,
              child: GestureDetector(onTap: () {}),
            ),
          ),
        ),
      );
      await expectLater(
        tester,
        doesNotMeetGuideline(androidTapTargetGuideline),
      );
      await expectLater(
        tester,
        doesNotMeetGuideline(labeledTapTargetGuideline),
      );
      semantics.dispose();
    });

    testWidgets('Texto gris claro sobre blanco no pasa', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        const MaterialApp(
          home: ColoredBox(
            color: Colors.white,
            child: Center(
              child: Text(
                'Poco contraste',
                style: TextStyle(color: Color(0xFFCCCCCC), fontSize: 14),
              ),
            ),
          ),
        ),
      );
      await expectLater(tester, doesNotMeetGuideline(textContrastGuideline));
      semantics.dispose();
    });
  });
}
