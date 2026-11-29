import 'dart:math';

import 'trivia_question.dart';

/// Umbral de RF-TRV-05: con menos Pokemon con imagen local las opciones se
/// repetirian demasiado entre preguntas, asi que se pide ver mas del catalogo.
const minTriviaPokemon = 20;
const triviaOptionCount = 4;
const triviaRoundLength = 10;

sealed class TriviaSetup {
  const TriviaSetup();
}

final class TriviaReady extends TriviaSetup {
  const TriviaReady(this.questions);

  final List<TriviaQuestion> questions;
}

/// No hay datos locales suficientes; la UI explica cuantos faltan.
final class TriviaNotEnoughData extends TriviaSetup {
  const TriviaNotEnoughData({required this.available});

  final int available;
  int get required => minTriviaPokemon;
}

/// Arma una partida con datos locales. [Random] inyectable para probarla.
class TriviaGenerator {
  TriviaGenerator([Random? random]) : _random = random ?? Random();

  final Random _random;

  TriviaSetup prepare(List<TriviaCandidate> candidates) {
    // Un nombre por opcion: dos formas con el mismo nombre serian ambiguas.
    final pool = {for (final candidate in candidates) candidate.name: candidate}
        .values
        .toList();
    if (pool.length < minTriviaPokemon) {
      return TriviaNotEnoughData(available: pool.length);
    }
    pool.shuffle(_random);
    // Las respuestas no se repiten dentro de la partida.
    final answers = pool.take(triviaRoundLength);
    return TriviaReady([for (final answer in answers) _question(answer, pool)]);
  }

  TriviaQuestion _question(TriviaCandidate answer, List<TriviaCandidate> pool) {
    final others = [
      for (final candidate in pool)
        if (candidate.pokemonId != answer.pokemonId) candidate,
    ]..shuffle(_random);
    final options = [answer, ...others.take(triviaOptionCount - 1)]
      ..shuffle(_random);
    return TriviaQuestion(answer: answer, options: options);
  }
}
