import 'achievement.dart';
import 'trivia_game.dart';
import 'trivia_question.dart';
import 'trivia_result.dart';

/// Tamano del ranking local (RF-TRV-03).
const triviaRankingSize = 10;

abstract interface class TriviaRepository {
  /// Pokemon guardados con imagen local; de ellos salen preguntas y opciones.
  Future<List<TriviaCandidate>> loadCandidates();

  /// Guarda una partida terminada con cada respuesta y los logros que
  /// desbloquea, todo o nada.
  Future<TriviaSaved> saveGame(TriviaGame game, DateTime playedAt);

  /// Logros desbloqueados y cuando (RF-TRV-04).
  Stream<Map<Achievement, DateTime>> watchAchievements();

  /// Mejores partidas: mas puntos; si empatan, la mas antigua primero.
  Stream<List<TriviaResult>> watchRanking({int limit = triviaRankingSize});
}
