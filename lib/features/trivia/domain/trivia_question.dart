/// Pokemon que puede salir en la trivia: su imagen esta guardada en el
/// dispositivo, asi la partida funciona sin conexion (OF-09).
class TriviaCandidate {
  const TriviaCandidate({
    required this.pokemonId,
    required this.name,
    required this.imageUrl,
  });

  final int pokemonId;
  final String name;
  final String imageUrl;
}

/// "¿Quien es este Pokemon?": la silueta de [answer] y cuatro nombres.
class TriviaQuestion {
  const TriviaQuestion({required this.answer, required this.options});

  final TriviaCandidate answer;
  // Incluye a [answer] en una posicion al azar.
  final List<TriviaCandidate> options;

  bool isCorrect(TriviaCandidate choice) =>
      choice.pokemonId == answer.pokemonId;
}
