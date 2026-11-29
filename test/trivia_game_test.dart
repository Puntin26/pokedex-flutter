import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/features/trivia/domain/trivia_game.dart';
import 'package:pokedex/features/trivia/domain/trivia_generator.dart';
import 'package:pokedex/features/trivia/domain/trivia_question.dart';

import 'trivia_generator_test.dart' show pool;

TriviaGame newGame() => TriviaGame(
  (TriviaGenerator(Random(1)).prepare(pool(20)) as TriviaReady).questions,
);

TriviaCandidate wrongOption(TriviaQuestion question) =>
    question.options.firstWhere((option) => !question.isCorrect(option));

void main() {
  test('Acierto vale 10 mas los segundos que sobran (RF-TRV-02)', () {
    final game = newGame();
    final answered = game.answer(game.current.answer, secondsLeft: 12);

    expect(answered.isRevealed, isTrue);
    expect(answered.lastAnswer!.isCorrect, isTrue);
    expect(answered.score, 22);
  });

  test('Fallar o quedarse sin tiempo vale 0', () {
    final game = newGame();
    final wrong = game.answer(wrongOption(game.current), secondsLeft: 14);
    expect(wrong.score, 0);
    expect(wrong.lastAnswer!.isCorrect, isFalse);

    final late = wrong.next().timeOut();
    expect(late.lastAnswer!.chosen, isNull);
    expect(late.score, 0);
  });

  test('Segundos fuera de rango no inflan el puntaje', () {
    final game = newGame();
    expect(game.answer(game.current.answer, secondsLeft: 99).score, 25);
  });

  test('Partida completa: termina tras 10 y cuenta aciertos y racha', () {
    var game = newGame();
    // Acierta 3, falla 1, acierta 6.
    for (var i = 0; i < game.questions.length; i++) {
      final question = game.current;
      game = game.answer(
        i == 3 ? wrongOption(question) : question.answer,
        secondsLeft: 0,
      );
      expect(game.isLast, i == 9);
      game = game.next();
    }

    expect(game.isFinished, isTrue);
    expect(game.correctCount, 9);
    expect(game.bestStreak, 6);
    expect(game.score, 90);
  });

  test('No se puede responder dos veces ni saltar sin responder', () {
    final game = newGame();
    expect(game.next, throwsStateError);
    final answered = game.timeOut();
    expect(
      () => answered.answer(answered.current.answer, secondsLeft: 5),
      throwsStateError,
    );
  });
}
