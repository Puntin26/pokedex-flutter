import 'trivia_game.dart';

/// Logros de la trivia (RF-TRV-04). El nombre de cada valor es la clave que
/// se guarda en la tabla achievement: no se renombra.
enum Achievement {
  /// Terminar la primera partida.
  firstGame,

  /// Terminar 10 partidas.
  tenGames,

  /// Terminar 50 partidas.
  fiftyGames,

  /// 100 puntos o mas en una partida.
  score100,

  /// 10 aciertos seguidos (toda una partida sin fallar).
  perfectGame,
}

const tenGamesThreshold = 10;
const fiftyGamesThreshold = 50;
const score100Threshold = 100;
const perfectStreakThreshold = 10;

/// Logros que cumple quien acaba de terminar [game], con [gamesPlayed]
/// partidas terminadas en total (contando esta). Ya desbloqueados incluidos:
/// quien guarda decide cuales son nuevos.
Set<Achievement> achievementsEarned({
  required TriviaGame game,
  required int gamesPlayed,
}) => {
  if (gamesPlayed >= 1) Achievement.firstGame,
  if (gamesPlayed >= tenGamesThreshold) Achievement.tenGames,
  if (gamesPlayed >= fiftyGamesThreshold) Achievement.fiftyGames,
  if (game.score >= score100Threshold) Achievement.score100,
  if (game.bestStreak >= perfectStreakThreshold) Achievement.perfectGame,
};
