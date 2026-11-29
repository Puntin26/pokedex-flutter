import 'trivia_question.dart';

abstract interface class TriviaRepository {
  /// Pokemon guardados con imagen local; de ellos salen preguntas y opciones.
  Future<List<TriviaCandidate>> loadCandidates();
}
