import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/trivia_dependencies.dart';
import '../domain/trivia_game.dart';
import '../domain/trivia_generator.dart';
import '../domain/trivia_question.dart';

sealed class TriviaState {
  const TriviaState();
}

/// Antes de pulsar "Jugar": la pestana existe desde que abre la app.
final class TriviaIdle extends TriviaState {
  const TriviaIdle();
}

final class TriviaLoading extends TriviaState {
  const TriviaLoading();
}

/// Menos Pokemon con imagen local que el umbral (RF-TRV-05).
final class TriviaUnavailable extends TriviaState {
  const TriviaUnavailable({required this.available, required this.required});

  final int available;
  final int required;
}

final class TriviaLoadFailed extends TriviaState {
  const TriviaLoadFailed();
}

/// Partida en curso o terminada ([TriviaGame.isFinished]).
final class TriviaPlaying extends TriviaState {
  const TriviaPlaying(this.game, {required this.secondsLeft});

  final TriviaGame game;
  final int secondsLeft;
}

/// Lleva la partida y su cuenta regresiva de 15 s por pregunta (RF-TRV-02).
class TriviaController extends Notifier<TriviaState> {
  Timer? _timer;

  @override
  TriviaState build() {
    ref.onDispose(_stopTimer);
    return const TriviaIdle();
  }

  Future<void> start() async {
    _stopTimer();
    state = const TriviaLoading();
    final List<TriviaCandidate> candidates;
    try {
      candidates = await ref.read(triviaRepositoryProvider).loadCandidates();
    } catch (error, stackTrace) {
      // SQLite no respondio: la pantalla ofrece reintentar.
      debugPrint('Trivia: no se pudieron leer los candidatos: $error');
      debugPrintStack(stackTrace: stackTrace);
      if (ref.mounted) state = const TriviaLoadFailed();
      return;
    }
    if (!ref.mounted) return;
    switch (ref.read(triviaGeneratorProvider).prepare(candidates)) {
      case TriviaReady(:final questions):
        _ask(TriviaGame(questions));
      case TriviaNotEnoughData(:final available, :final required):
        state = TriviaUnavailable(available: available, required: required);
    }
  }

  void answer(TriviaCandidate choice) {
    final current = state;
    if (current is! TriviaPlaying || !_isAsking(current.game)) return;
    _stopTimer();
    state = TriviaPlaying(
      current.game.answer(choice, secondsLeft: current.secondsLeft),
      secondsLeft: current.secondsLeft,
    );
  }

  void next() {
    final current = state;
    if (current is! TriviaPlaying || !current.game.isRevealed) return;
    final game = current.game.next();
    if (game.isFinished) {
      state = TriviaPlaying(game, secondsLeft: 0);
    } else {
      _ask(game);
    }
  }

  bool _isAsking(TriviaGame game) => !game.isFinished && !game.isRevealed;

  void _ask(TriviaGame game) {
    state = TriviaPlaying(game, secondsLeft: triviaSecondsPerQuestion);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    final current = state;
    if (current is! TriviaPlaying || !_isAsking(current.game)) {
      _stopTimer();
      return;
    }
    final secondsLeft = current.secondsLeft - 1;
    if (secondsLeft > 0) {
      state = TriviaPlaying(current.game, secondsLeft: secondsLeft);
      return;
    }
    _stopTimer();
    state = TriviaPlaying(current.game.timeOut(), secondsLeft: 0);
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
  }
}

final triviaControllerProvider =
    NotifierProvider<TriviaController, TriviaState>(TriviaController.new);
