import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex/app/home_shell.dart';
import 'package:pokedex/app/trivia_dependencies.dart';
import 'package:pokedex/core/database/app_database.dart';
import 'package:pokedex/features/pokemon/domain/pokemon.dart';
import 'package:pokedex/features/trivia/domain/trivia_game.dart';
import 'package:pokedex/features/trivia/data/local_trivia_repository.dart';
import 'package:pokedex/features/trivia/domain/achievement.dart';
import 'package:pokedex/features/trivia/domain/trivia_generator.dart';
import 'package:pokedex/features/trivia/domain/trivia_question.dart';
import 'package:pokedex/features/trivia/domain/trivia_repository.dart';
import 'package:pokedex/features/trivia/domain/trivia_result.dart';
import 'package:pokedex/features/trivia/presentation/trivia_controller.dart';

import 'support/home_navigation.dart';
import 'support/app_harness.dart';

Pokemon withImage(int id) => Pokemon(
  id: id,
  nationalNumber: id,
  name: 'pokemon-$id',
  imageUrl: 'https://example.com/$id.png',
  updatedAt: DateTime.utc(2026),
  types: const [
    PokemonTypeSlot(type: PokemonType(id: 12, name: 'grass'), slot: 1),
  ],
);

void main() {
  late AppHarness app;

  setUp(() => app = AppHarness());
  tearDown(() => app.database.close());

  // Pokemon del catalogo cuya imagen ya esta guardada en el dispositivo.
  Future<void> seedWithImages(WidgetTester tester, int count) async {
    final items = [for (var id = 1; id <= count; id++) withImage(id)];
    await app.seed(tester, items);
    await tester.runAsync(() async {
      for (final item in items) {
        await app.database
            .into(app.database.imageCacheEntries)
            .insertOnConflictUpdate(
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

  Future<void> openTrivia(WidgetTester tester, {double textScale = 1}) async {
    await app.mount(
      tester,
      textScale: textScale,
      overrides: [
        triviaGeneratorProvider.overrideWithValue(TriviaGenerator(Random(1))),
      ],
    );
    await goToHomeTab(tester, 'Trivia');
  }

  Future<void> play(WidgetTester tester) async {
    // Con texto grande el boton puede quedar abajo: se desplaza como el usuario.
    await tester.ensureVisible(find.text('Jugar'));
    await tester.tap(find.text('Jugar'));
    await app.settle(tester);
  }

  TriviaGame game() =>
      (app.container!.read(triviaControllerProvider) as TriviaPlaying).game;

  String answerName() => 'Pokemon ${game().current.answer.pokemonId}';

  Finder silhouette() => find.byType(ColorFiltered);

  testWidgets('Sin suficientes imagenes explica cuantas faltan (RF-TRV-05)', (
    tester,
  ) async {
    await seedWithImages(tester, 5);
    await openTrivia(tester);
    await play(tester);

    expect(find.textContaining('hacen falta 20'), findsOneWidget);
    expect(find.textContaining('hay 5'), findsOneWidget);
    await tester.tap(find.text('Ir al catálogo'));
    await tester.pumpAndSettle();
    expect(app.container!.read(homeTabProvider), HomeTab.catalog);
  });

  testWidgets('Al volver del catalogo cuenta de nuevo las imagenes guardadas', (
    tester,
  ) async {
    await seedWithImages(tester, 5);
    await openTrivia(tester);
    await play(tester);
    await tester.tap(find.text('Ir al catálogo'));
    await tester.pumpAndSettle();

    // Mientras mira el catalogo se guardan las imagenes que faltaban.
    await seedWithImages(tester, 20);
    await goToHomeTab(tester, 'Trivia');

    expect(find.textContaining('hay 5'), findsNothing);
    await play(tester);
    expect(find.text('Pregunta 1 de 10'), findsOneWidget);
  });

  testWidgets('No arranca sola: espera a "Jugar" sin correr el reloj', (
    tester,
  ) async {
    await seedWithImages(tester, 20);
    await openTrivia(tester);

    expect(find.text('Jugar'), findsOneWidget);
    expect(app.container!.read(triviaControllerProvider), isA<TriviaIdle>());
  });

  testWidgets('Silueta, acierto revelado y puntaje (RF-TRV-01/02)', (
    tester,
  ) async {
    await seedWithImages(tester, 20);
    await openTrivia(tester);
    await play(tester);

    expect(find.text('Pregunta 1 de 10'), findsOneWidget);
    expect(find.text('Puntos: 0'), findsOneWidget);
    expect(find.text('15 s'), findsOneWidget);
    expect(silhouette(), findsOneWidget);
    expect(find.byType(OutlinedButton), findsNWidgets(4));
    // El nombre no se revela al lector de pantalla mientras se pregunta.
    expect(
      tester.widget<Image>(find.byType(Image)).semanticLabel,
      'Silueta de un Pokémon misterioso',
    );

    await tester.pump(const Duration(seconds: 2));
    final name = answerName();
    await tester.tap(find.text(name));
    await tester.pump();

    expect(silhouette(), findsNothing);
    // El Pokemon se revela con su nombre sobre el escenario.
    expect(find.text('¡Es $name!'), findsOneWidget);
    expect(find.text('¡Correcto! +23 puntos'), findsOneWidget);
    expect(find.text('Puntos: 23'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
    // Respondida, el reloj se detiene.
    await tester.pump(const Duration(seconds: 5));
    expect(find.text('13 s'), findsOneWidget);
  });

  // Vertical y acostado con letra al 200 %: el boton nunca se desplaza.
  for (final (width, height, scale) in [
    (360.0, 640.0, 1.0),
    (740.0, 360.0, 2.0),
  ]) {
    testWidgets(
      'En ${width.toInt()}x${height.toInt()} al ${(scale * 100).toInt()} % '
      '"Siguiente" se ve sin desplazar',
      (tester) async {
        await seedWithImages(tester, 20);
        await app.mount(
          tester,
          width: width,
          height: height,
          textScale: scale,
          overrides: [
            triviaGeneratorProvider.overrideWithValue(
              TriviaGenerator(Random(1)),
            ),
          ],
        );
        app.container!.read(homeTabProvider.notifier).select(HomeTab.trivia);
        await tester.pumpAndSettle();
        await play(tester);

        // Las opciones si pueden quedar abajo: se baja hasta ellas.
        await tester.ensureVisible(find.text(answerName()));
        await tester.tap(find.text(answerName()));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        // Fijo abajo y dentro de la pantalla: se toca sin hacer scroll.
        final next = find.ancestor(
          of: find.text('Siguiente'),
          matching: find.byType(FilledButton),
        );
        expect(next.hitTestable(), findsOneWidget);
        expect(tester.getRect(next).bottom, lessThanOrEqualTo(height));
        expect(tester.takeException(), isNull);
        await tester.tap(next);
        await tester.pump();
        expect(find.text('Pregunta 2 de 10'), findsOneWidget);
      },
    );
  }

  testWidgets('Respuesta incorrecta muestra cual era', (tester) async {
    await seedWithImages(tester, 20);
    await openTrivia(tester);
    await play(tester);

    final name = answerName();
    final wrong = game().current.options.firstWhere(
      (option) => !game().current.isCorrect(option),
    );
    await tester.tap(find.text('Pokemon ${wrong.pokemonId}'));
    await tester.pump();

    expect(find.text('Incorrecto. Era $name.'), findsOneWidget);
    expect(find.byIcon(Icons.cancel), findsOneWidget);
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
    expect(find.text('Puntos: 0'), findsOneWidget);
  });

  testWidgets('A los 15 s se acaba el tiempo y vale 0', (tester) async {
    await seedWithImages(tester, 20);
    await openTrivia(tester);
    await play(tester);

    final name = answerName();
    await tester.pump(const Duration(seconds: 14));
    expect(find.text('1 s'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Se acabó el tiempo. Era $name.'), findsOneWidget);
    expect(silhouette(), findsNothing);
    expect(find.text('Puntos: 0'), findsOneWidget);
  });

  testWidgets('Partida completa offline: resultado y jugar otra vez (PA-11)', (
    tester,
  ) async {
    await seedWithImages(tester, 20);
    await openTrivia(tester);
    await play(tester);

    for (var i = 0; i < 10; i++) {
      await tester.tap(find.text(answerName()));
      await tester.pump();
      // La racha aparece desde el segundo acierto seguido.
      expect(
        find.text('Racha de ${i + 1}'),
        i == 0 ? findsNothing : findsOneWidget,
      );
      await tester.tap(find.text(i == 9 ? 'Ver resultado' : 'Siguiente'));
      await tester.pump();
    }

    expect(find.text('¡Partida terminada!'), findsOneWidget);
    // Puntaje grande, aciertos, mejor racha y 3 estrellas por partida perfecta.
    expect(find.text('250 puntos'), findsOneWidget);
    expect(find.text('Aciertos: 10 de 10'), findsOneWidget);
    expect(find.text('Mejor racha: 10'), findsOneWidget);
    expect(find.bySemanticsLabel('3 de 3 estrellas'), findsOneWidget);

    // Se guarda sola y aparece en el ranking marcada como nueva (RF-TRV-03).
    await app.settle(tester);
    final finished =
        app.container!.read(triviaControllerProvider) as TriviaFinished;
    expect(finished.save, TriviaSaveStatus.saved);
    expect(find.text('Ranking local'), findsOneWidget);
    expect(find.text('Nueva'), findsOneWidget);
    // Partida perfecta: estrena tres logros con aviso visual (RF-TRV-04).
    expect(find.text('¡Logro desbloqueado!'), findsNWidgets(3));
    expect(find.text('Partida perfecta'), findsNWidgets(2));
    expect(find.text('Logros (3 de 5)'), findsOneWidget);
    expect(find.byIcon(Icons.lock_outline), findsNWidgets(2));
    expect(
      find.ancestor(of: find.text('Nueva'), matching: find.byType(ListTile)),
      findsOneWidget,
    );

    await tester.ensureVisible(find.text('Jugar otra vez'));
    await tester.tap(find.text('Jugar otra vez'));
    await app.settle(tester);
    expect(find.text('Pregunta 1 de 10'), findsOneWidget);
    expect(find.text('Puntos: 0'), findsOneWidget);
  });

  testWidgets('El inicio muestra el ranking vacio', (tester) async {
    await seedWithImages(tester, 20);
    await openTrivia(tester);

    expect(find.text('Ranking local'), findsOneWidget);
    expect(find.text('Aún no hay partidas guardadas.'), findsOneWidget);
  });

  testWidgets('El inicio muestra los logros bloqueados con su umbral', (
    tester,
  ) async {
    await seedWithImages(tester, 20);
    await openTrivia(tester);

    expect(find.text('Logros (0 de 5)'), findsOneWidget);
    expect(find.byIcon(Icons.lock_outline), findsNWidgets(5));
    expect(find.textContaining('Termina 10 partidas.'), findsOneWidget);
    expect(find.textContaining('Bloqueado'), findsNWidgets(5));
  });

  testWidgets('Si no se puede guardar, lo avisa y conserva el resultado', (
    tester,
  ) async {
    await seedWithImages(tester, 20);
    await app.mount(
      tester,
      overrides: [
        triviaGeneratorProvider.overrideWithValue(TriviaGenerator(Random(1))),
        triviaRepositoryProvider.overrideWithValue(
          _FailingSave(LocalTriviaRepository(app.database)),
        ),
      ],
    );
    app.container!.read(homeTabProvider.notifier).select(HomeTab.trivia);
    await tester.pumpAndSettle();
    await play(tester);
    for (var i = 0; i < 10; i++) {
      await tester.tap(find.text(answerName()));
      await tester.pump();
      await tester.tap(find.text(i == 9 ? 'Ver resultado' : 'Siguiente'));
      await tester.pump();
    }
    await app.settle(tester);

    expect(
      find.textContaining('No se pudo guardar el resultado'),
      findsOneWidget,
    );
    expect(find.textContaining('Aciertos: 10 de 10'), findsOneWidget);
    expect(find.text('Aún no hay partidas guardadas.'), findsOneWidget);
  });

  testWidgets('Texto al 200 % en pantalla estrecha sin desbordes', (
    tester,
  ) async {
    await seedWithImages(tester, 20);
    await app.mount(
      tester,
      width: 320,
      height: 700,
      textScale: 2,
      overrides: [
        triviaGeneratorProvider.overrideWithValue(TriviaGenerator(Random(1))),
      ],
    );
    app.container!.read(homeTabProvider.notifier).select(HomeTab.trivia);
    await tester.pumpAndSettle();
    await play(tester);

    expect(find.text('Pregunta 1 de 10'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

/// Lee de verdad pero no puede guardar (disco lleno, base bloqueada...).
class _FailingSave implements TriviaRepository {
  _FailingSave(this.inner);

  final TriviaRepository inner;

  @override
  Future<List<TriviaCandidate>> loadCandidates() => inner.loadCandidates();

  @override
  Future<TriviaSaved> saveGame(TriviaGame game, DateTime playedAt) =>
      Future.error(StateError('base bloqueada'));

  @override
  Stream<Map<Achievement, DateTime>> watchAchievements() =>
      inner.watchAchievements();

  @override
  Stream<List<TriviaResult>> watchRanking({int limit = triviaRankingSize}) =>
      inner.watchRanking(limit: limit);
}
