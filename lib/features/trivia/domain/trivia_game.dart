import 'trivia_question.dart';

/// Tiempo por pregunta (RF-TRV-02).
const triviaSecondsPerQuestion = 15;

/// Puntos por acierto; se suma un punto por cada segundo que sobra.
const triviaPointsPerCorrect = 10;

/// Respuesta dada a una pregunta; [chosen] es null si se acabo el tiempo.
class TriviaAnswer {
  const TriviaAnswer({
    required this.question,
    required this.chosen,
    required this.secondsLeft,
  });

  final TriviaQuestion question;
  final TriviaCandidate? chosen;
  final int secondsLeft;

  bool get isCorrect {
    final choice = chosen;
    return choice != null && question.isCorrect(choice);
  }

  int get points => isCorrect ? triviaPointsPerCorrect + secondsLeft : 0;
}

/// Partida inmutable: cada accion devuelve una partida nueva.
/// Fases: preguntando -> revelada (ya respondida) -> siguiente o terminada.
class TriviaGame {
  TriviaGame(List<TriviaQuestion> questions)
    : this._(List.unmodifiable(questions), const [], 0);

  const TriviaGame._(this.questions, this.answers, this.index);

  final List<TriviaQuestion> questions;
  final List<TriviaAnswer> answers;
  final int index;

  bool get isFinished => index >= questions.length;
  bool get isRevealed => !isFinished && answers.length > index;
  bool get isLast => index == questions.length - 1;
  TriviaQuestion get current => questions[index];
  TriviaAnswer? get lastAnswer => isRevealed ? answers.last : null;

  int get score => answers.fold(0, (sum, answer) => sum + answer.points);
  int get correctCount => answers.where((answer) => answer.isCorrect).length;

  /// Mayor cantidad de aciertos seguidos (para logros, RF-TRV-04).
  int get bestStreak {
    var best = 0;
    var streak = 0;
    for (final answer in answers) {
      streak = answer.isCorrect ? streak + 1 : 0;
      if (streak > best) best = streak;
    }
    return best;
  }

  TriviaGame answer(TriviaCandidate choice, {required int secondsLeft}) =>
      _record(choice, secondsLeft.clamp(0, triviaSecondsPerQuestion));

  TriviaGame timeOut() => _record(null, 0);

  TriviaGame next() {
    if (!isRevealed) throw StateError('Primero se responde la pregunta.');
    return TriviaGame._(questions, answers, index + 1);
  }

  TriviaGame _record(TriviaCandidate? choice, int secondsLeft) {
    if (isFinished || isRevealed) {
      throw StateError('La pregunta ya fue respondida.');
    }
    return TriviaGame._(questions, [
      ...answers,
      TriviaAnswer(question: current, chosen: choice, secondsLeft: secondsLeft),
    ], index);
  }
}
