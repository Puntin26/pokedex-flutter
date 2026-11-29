/// Partida terminada y guardada; forma el ranking local (RF-TRV-03).
class TriviaResult {
  const TriviaResult({
    required this.id,
    required this.score,
    required this.correctAnswers,
    required this.totalQuestions,
    required this.playedAt,
  });

  final int id;
  final int score;
  final int correctAnswers;
  final int totalQuestions;
  final DateTime playedAt;
}
