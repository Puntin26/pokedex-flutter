import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/features/trivia/domain/trivia_generator.dart';
import 'package:pokedex/features/trivia/domain/trivia_question.dart';

List<TriviaCandidate> pool(int count) => [
  for (var id = 1; id <= count; id++)
    TriviaCandidate(
      pokemonId: id,
      name: 'pokemon-$id',
      imageUrl: 'https://example.com/$id.png',
    ),
];

TriviaReady ready(TriviaSetup setup) {
  expect(setup, isA<TriviaReady>());
  return setup as TriviaReady;
}

void main() {
  test('Arma 10 preguntas de 4 opciones distintas con la respuesta', () {
    final round = ready(TriviaGenerator(Random(1)).prepare(pool(25)));

    expect(round.questions, hasLength(triviaRoundLength));
    for (final question in round.questions) {
      final ids = question.options.map((o) => o.pokemonId).toSet();
      expect(ids, hasLength(triviaOptionCount));
      expect(ids, contains(question.answer.pokemonId));
    }
  });

  test('Las respuestas no se repiten dentro de una partida', () {
    final round = ready(TriviaGenerator(Random(2)).prepare(pool(20)));

    final answers = round.questions.map((q) => q.answer.pokemonId).toSet();
    expect(answers, hasLength(triviaRoundLength));
  });

  test('La respuesta no queda siempre en la misma posicion', () {
    final round = ready(TriviaGenerator(Random(3)).prepare(pool(40)));

    final positions = {
      for (final q in round.questions)
        q.options.indexWhere((o) => o.pokemonId == q.answer.pokemonId),
    };
    expect(positions.length, greaterThan(1));
  });

  test(
    'Misma semilla, misma partida (generador determinista para pruebas)',
    () {
      List<int> answers(int seed) =>
          ready(TriviaGenerator(Random(seed)).prepare(pool(30))).questions
              .map((q) => q.answer.pokemonId)
              .toList();

      expect(answers(7), answers(7));
    },
  );

  test('isCorrect solo acepta la respuesta', () {
    final question = ready(TriviaGenerator(Random(4)).prepare(pool(20)))
        .questions
        .first;

    for (final option in question.options) {
      expect(
        question.isCorrect(option),
        option.pokemonId == question.answer.pokemonId,
      );
    }
  });

  test('Con menos de 20 Pokemon con imagen avisa cuantos hay (RF-TRV-05)', () {
    final setup = TriviaGenerator(Random(5)).prepare(pool(19));

    expect(setup, isA<TriviaNotEnoughData>());
    final notEnough = setup as TriviaNotEnoughData;
    expect(notEnough.available, 19);
    expect(notEnough.required, minTriviaPokemon);
  });

  test('Nombres repetidos cuentan una vez para el umbral y las opciones', () {
    final repeated = [
      ...pool(19),
      const TriviaCandidate(
        pokemonId: 99,
        name: 'pokemon-1',
        imageUrl: 'https://example.com/99.png',
      ),
    ];

    expect(
      TriviaGenerator(Random(6)).prepare(repeated),
      isA<TriviaNotEnoughData>(),
    );
    final round = ready(
      TriviaGenerator(Random(6)).prepare([...repeated, ...pool(21).skip(19)]),
    );
    for (final question in round.questions) {
      final names = question.options.map((o) => o.name).toSet();
      expect(names, hasLength(triviaOptionCount));
    }
  });
}
