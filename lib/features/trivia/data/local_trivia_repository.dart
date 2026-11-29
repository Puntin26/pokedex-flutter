import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../domain/achievement.dart';
import '../domain/trivia_game.dart';
import '../domain/trivia_question.dart';
import '../domain/trivia_repository.dart';
import '../domain/trivia_result.dart';

class LocalTriviaRepository implements TriviaRepository {
  LocalTriviaRepository(this.database);

  final AppDatabase database;

  @override
  Future<List<TriviaCandidate>> loadCandidates() async {
    final pokemon = database.pokemonRecords;
    final images = database.imageCacheEntries;
    // Solo formas por defecto: "pikachu-cosplay" no es una respuesta justa.
    final query =
        database.select(pokemon).join([
            innerJoin(images, images.url.equalsExp(pokemon.imageUrl)),
          ])
          ..where(pokemon.isDefault.equals(true))
          ..orderBy([OrderingTerm.asc(pokemon.nationalNumber)]);
    final rows = await query.get();
    return [
      for (final row in rows)
        TriviaCandidate(
          pokemonId: row.readTable(pokemon).id,
          name: row.readTable(pokemon).name,
          imageUrl: row.readTable(images).url,
        ),
    ];
  }

  @override
  Future<TriviaSaved> saveGame(TriviaGame game, DateTime playedAt) {
    if (!game.isFinished) {
      throw ArgumentError.value(game, 'game', 'La partida no ha terminado.');
    }
    // Resultado y respuestas juntos: nunca queda un resultado sin respuestas.
    return database.transaction(() async {
      final id = await database
          .into(database.triviaResults)
          .insert(
            TriviaResultsCompanion.insert(
              score: game.score,
              correctAnswers: game.correctCount,
              totalQuestions: game.questions.length,
              playedAt: playedAt,
            ),
          );
      await database.batch((batch) {
        batch.insertAll(database.triviaAnswers, [
          for (final answer in game.answers)
            TriviaAnswersCompanion.insert(
              triviaResultId: id,
              pokemonId: answer.question.answer.pokemonId,
              correct: answer.isCorrect,
              // Sin respuesta (tiempo agotado) no hay tiempo de respuesta.
              answeredInMs: Value(
                answer.chosen == null
                    ? null
                    : (triviaSecondsPerQuestion - answer.secondsLeft) * 1000,
              ),
            ),
        ]);
      });
      final unlocked = await _unlockAchievements(game, playedAt);
      return TriviaSaved(
        result: TriviaResult(
          id: id,
          score: game.score,
          correctAnswers: game.correctCount,
          totalQuestions: game.questions.length,
          playedAt: playedAt,
        ),
        unlocked: unlocked,
      );
    });
  }

  // Dentro de la transaccion de saveGame: el conteo incluye esta partida.
  Future<Set<Achievement>> _unlockAchievements(
    TriviaGame game,
    DateTime unlockedAt,
  ) async {
    final count = database.triviaResults.id.count();
    final gamesPlayed = await (database.selectOnly(
      database.triviaResults,
    )..addColumns([count])).map((row) => row.read(count)!).getSingle();
    final earned = achievementsEarned(game: game, gamesPlayed: gamesPlayed);
    final already = {
      for (final row in await database.select(database.achievements).get())
        row.key,
    };
    final unlocked = {
      for (final achievement in earned)
        if (!already.contains(achievement.name)) achievement,
    };
    for (final achievement in unlocked) {
      await database
          .into(database.achievements)
          .insert(
            AchievementsCompanion.insert(
              key: achievement.name,
              unlockedAt: unlockedAt,
            ),
          );
    }
    return unlocked;
  }

  @override
  Stream<Map<Achievement, DateTime>> watchAchievements() {
    final byKey = {for (final value in Achievement.values) value.name: value};
    return database
        .select(database.achievements)
        .watch()
        .map(
          (rows) => {
            // Una clave que esta version no conoce se ignora en vez de fallar.
            for (final row in rows) ?byKey[row.key]: row.unlockedAt.toUtc(),
          },
        );
  }

  @override
  Stream<List<TriviaResult>> watchRanking({int limit = triviaRankingSize}) {
    final results = database.triviaResults;
    final query = database.select(results)
      ..orderBy([
        (row) => OrderingTerm.desc(row.score),
        (row) => OrderingTerm.asc(row.playedAt),
        (row) => OrderingTerm.asc(row.id),
      ])
      ..limit(limit);
    return query.watch().map(
      (rows) => [
        for (final row in rows)
          TriviaResult(
            id: row.id,
            score: row.score,
            correctAnswers: row.correctAnswers,
            totalQuestions: row.totalQuestions,
            playedAt: row.playedAt.toUtc(),
          ),
      ],
    );
  }
}
