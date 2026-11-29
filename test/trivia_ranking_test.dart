import 'dart:io';
import 'dart:math';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/core/database/app_database.dart';
import 'package:pokedex/core/domain/sync_metadata.dart';
import 'package:pokedex/features/pokemon/data/local_pokemon_repository.dart';
import 'package:pokedex/features/trivia/data/local_trivia_repository.dart';
import 'package:pokedex/features/trivia/domain/trivia_game.dart';
import 'package:pokedex/features/trivia/domain/trivia_generator.dart';

import 'local_trivia_repository_test.dart' show pokemon;
import 'trivia_generator_test.dart' show pool;

/// Partida terminada que acierta las primeras [correct] preguntas.
TriviaGame finishedGame({int correct = 10, int secondsLeft = 0, int seed = 1}) {
  var game = TriviaGame(
    (TriviaGenerator(Random(seed)).prepare(pool(20)) as TriviaReady).questions,
  );
  for (var i = 0; i < game.questions.length; i++) {
    game = i < correct
        ? game.answer(game.current.answer, secondsLeft: secondsLeft)
        : game.timeOut();
    game = game.next();
  }
  return game;
}

Future<void> seedCatalog(AppDatabase database) =>
    LocalPokemonRepository(database).savePage(
      [for (var id = 1; id <= 20; id++) pokemon(id)],
      SyncMetadata(
        resourceKey: 'pokemon_catalog',
        nextOffset: 20,
        totalCount: 20,
        status: SyncStatus.success,
        lastSuccessAt: DateTime.utc(2026),
        isComplete: true,
      ),
    );

void main() {
  late AppDatabase database;
  late LocalTriviaRepository repository;

  setUp(() async {
    database = AppDatabase(NativeDatabase.memory());
    repository = LocalTriviaRepository(database);
    await seedCatalog(database);
  });
  tearDown(() => database.close());

  test('Guarda resultado y las 10 respuestas (RF-TRV-03)', () async {
    final game = finishedGame(correct: 7, secondsLeft: 5);
    final saved = await repository.saveGame(game, DateTime.utc(2026, 11, 29));
    final result = saved.result;

    expect(result.score, 7 * 15);
    expect(result.correctAnswers, 7);
    expect(result.totalQuestions, 10);
    final answers = await database.select(database.triviaAnswers).get();
    expect(answers, hasLength(10));
    expect(answers.every((a) => a.triviaResultId == result.id), isTrue);
    expect(answers.where((a) => a.correct), hasLength(7));
    // Acierto a 5 s del final: tardo 10 s. Sin respuesta: sin tiempo.
    expect(answers.first.answeredInMs, 10000);
    expect(answers.last.answeredInMs, isNull);
  });

  test('Una partida sin terminar no se guarda', () async {
    final unfinished = TriviaGame(finishedGame().questions);

    expect(
      () => repository.saveGame(unfinished, DateTime.utc(2026)),
      throwsArgumentError,
    );
    expect(await database.select(database.triviaResults).get(), isEmpty);
  });

  test('Si falla una respuesta no queda el resultado a medias', () async {
    // Sin el catalogo, las respuestas violan la FK hacia pokemon.
    await database.customStatement('PRAGMA foreign_keys = ON');
    await database.delete(database.pokemonRecords).go();

    await expectLater(
      repository.saveGame(finishedGame(), DateTime.utc(2026)),
      throwsA(anything),
    );
    expect(await database.select(database.triviaResults).get(), isEmpty);
    expect(await database.select(database.triviaAnswers).get(), isEmpty);
  });

  test('Ranking: mas puntos primero, empate por antiguedad, top 10', () async {
    for (var i = 0; i < 12; i++) {
      await repository.saveGame(
        finishedGame(correct: i % 6),
        DateTime.utc(2026, 11, 1 + i),
      );
    }

    final ranking = await repository.watchRanking().first;
    expect(ranking, hasLength(10));
    expect(ranking.map((r) => r.score), [
      50,
      50,
      40,
      40,
      30,
      30,
      20,
      20,
      10,
      10,
    ]);
    // Empate de 50: la del dia 6 va antes que la del dia 12.
    expect(ranking.first.playedAt, DateTime.utc(2026, 11, 6));
    expect(ranking[1].playedAt, DateTime.utc(2026, 11, 12));
  });

  test('El ranking se actualiza solo al guardar una partida', () async {
    final updates = repository.watchRanking();
    final expectation = expectLater(
      updates.map((ranking) => ranking.length),
      emitsInOrder([0, 1]),
    );
    await Future<void>.delayed(Duration.zero);
    await repository.saveGame(finishedGame(), DateTime.utc(2026));
    await expectation;
  });

  test(
    'Una nueva sync del catalogo no borra resultados (OF-21, PS-11)',
    () async {
      await repository.saveGame(finishedGame(), DateTime.utc(2026));
      await seedCatalog(database);

      expect(await repository.watchRanking().first, hasLength(1));
      expect(
        await database.select(database.triviaAnswers).get(),
        hasLength(10),
      );
    },
  );

  test('Los resultados sobreviven a reiniciar la app', () async {
    final folder = Directory.systemTemp.createTempSync('trivia_');
    addTearDown(() => folder.deleteSync(recursive: true));
    final file = File('${folder.path}/pokedex.sqlite');
    final before = AppDatabase(NativeDatabase(file));
    await seedCatalog(before);
    await LocalTriviaRepository(before)
        .saveGame(finishedGame(), DateTime.utc(2026));
    await before.close();

    final after = AppDatabase(NativeDatabase(file));
    addTearDown(after.close);
    final ranking = await LocalTriviaRepository(after).watchRanking().first;
    expect(ranking.single.score, 100);
  });
}
