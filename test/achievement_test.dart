import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/core/database/app_database.dart';
import 'package:pokedex/features/trivia/data/local_trivia_repository.dart';
import 'package:pokedex/features/trivia/domain/achievement.dart';

import 'trivia_ranking_test.dart' show finishedGame, seedCatalog;

void main() {
  group('Umbrales documentados (RF-TRV-04)', () {
    test('Partidas: 1, 10 y 50 exactas desbloquean; una menos no', () {
      final game = finishedGame(correct: 0);
      Set<Achievement> after(int games) =>
          achievementsEarned(game: game, gamesPlayed: games);

      expect(after(1), {Achievement.firstGame});
      expect(after(9), isNot(contains(Achievement.tenGames)));
      expect(after(10), contains(Achievement.tenGames));
      expect(after(49), isNot(contains(Achievement.fiftyGames)));
      expect(after(50), contains(Achievement.fiftyGames));
    });

    test('Puntos: 100 desbloquea, 99 no', () {
      // 9 aciertos con 1 s de sobra = 99; con 2 s = 108.
      expect(
        achievementsEarned(
          game: finishedGame(correct: 9, secondsLeft: 1),
          gamesPlayed: 1,
        ),
        isNot(contains(Achievement.score100)),
      );
      expect(
        achievementsEarned(game: finishedGame(correct: 10), gamesPlayed: 1),
        contains(Achievement.score100),
      );
    });

    test('Racha: 10 seguidos desbloquea, 9 no', () {
      expect(
        achievementsEarned(game: finishedGame(correct: 9), gamesPlayed: 1),
        isNot(contains(Achievement.perfectGame)),
      );
      expect(
        achievementsEarned(game: finishedGame(correct: 10), gamesPlayed: 1),
        contains(Achievement.perfectGame),
      );
    });
  });

  group('Guardado de logros', () {
    late AppDatabase database;
    late LocalTriviaRepository repository;

    setUp(() async {
      database = AppDatabase(NativeDatabase.memory());
      repository = LocalTriviaRepository(database);
      await seedCatalog(database);
    });
    tearDown(() => database.close());

    test('Se desbloquean una sola vez y conservan su fecha', () async {
      final first = await repository.saveGame(
        finishedGame(correct: 10),
        DateTime.utc(2026, 11, 1),
      );
      expect(first.unlocked, {
        Achievement.firstGame,
        Achievement.score100,
        Achievement.perfectGame,
      });

      final second = await repository.saveGame(
        finishedGame(correct: 10),
        DateTime.utc(2026, 11, 2),
      );
      expect(second.unlocked, isEmpty);

      final unlocked = await repository.watchAchievements().first;
      expect(unlocked, hasLength(3));
      expect(unlocked[Achievement.firstGame], DateTime.utc(2026, 11, 1));
    });

    test('La decima partida desbloquea Entrenador constante', () async {
      for (var i = 1; i <= 9; i++) {
        final saved = await repository.saveGame(
          finishedGame(correct: 0),
          DateTime.utc(2026, 11, i),
        );
        expect(saved.unlocked, isNot(contains(Achievement.tenGames)));
      }
      final tenth = await repository.saveGame(
        finishedGame(correct: 0),
        DateTime.utc(2026, 11, 10),
      );
      expect(tenth.unlocked, {Achievement.tenGames});
    });

    test('Si la partida no se guarda, tampoco el logro', () async {
      await database.customStatement('PRAGMA foreign_keys = ON');
      await database.delete(database.pokemonRecords).go();

      await expectLater(
        repository.saveGame(finishedGame(), DateTime.utc(2026)),
        throwsA(anything),
      );
      expect(await repository.watchAchievements().first, isEmpty);
    });

    test('Una clave desconocida en la tabla se ignora', () async {
      await database
          .into(database.achievements)
          .insert(
            AchievementsCompanion.insert(
              key: 'logro-de-otra-version',
              unlockedAt: DateTime.utc(2026),
            ),
          );

      expect(await repository.watchAchievements().first, isEmpty);
    });

    test('Una nueva sync del catalogo no borra logros (OF-21)', () async {
      await repository.saveGame(finishedGame(), DateTime.utc(2026));
      await seedCatalog(database);

      expect(
        (await repository.watchAchievements().first).keys,
        contains(Achievement.firstGame),
      );
    });
  });
}
