import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/clock_provider.dart';
import '../../../app/trivia_dependencies.dart';
import '../domain/achievement.dart';
import '../domain/trivia_game.dart';
import '../domain/trivia_generator.dart';
import '../domain/trivia_question.dart';
import '../domain/trivia_result.dart';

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

/// Partida en curso (preguntando o con la respuesta revelada).
final class TriviaPlaying extends TriviaState {
  const TriviaPlaying(this.game, {required this.secondsLeft});

  final TriviaGame game;
  final int secondsLeft;
}

enum TriviaSaveStatus { saving, saved, failed }

/// Partida terminada; se guarda sola para el ranking (RF-TRV-03).
final class TriviaFinished extends TriviaState {
  const TriviaFinished(
    this.game, {
    required this.save,
    this.result,
    this.unlocked = const {},
  });

  final TriviaGame game;
  final TriviaSaveStatus save;
  // Con valor una vez guardada.
  final TriviaResult? result;
  // Logros que esta partida desbloqueo por primera vez (RF-TRV-04).
  final Set<Achievement> unlocked;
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

  /// Vuelve al inicio si se mostraba que faltan imagenes: desde entonces el
  /// catalogo pudo guardar mas, y "Jugar" las cuenta otra vez.
  void dismissUnavailable() {
    if (state is TriviaUnavailable) state = const TriviaIdle();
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
      state = TriviaFinished(game, save: TriviaSaveStatus.saving);
      unawaited(_save(game));
    } else {
      _ask(game);
    }
  }

  Future<void> _save(TriviaGame game) async {
    TriviaFinished finished;
    try {
      final saved = await ref
          .read(triviaRepositoryProvider)
          .saveGame(game, ref.read(clockProvider)());
      finished = TriviaFinished(
        game,
        save: TriviaSaveStatus.saved,
        result: saved.result,
        unlocked: saved.unlocked,
      );
    } catch (error, stackTrace) {
      // La partida sigue en pantalla; solo falta en el ranking.
      debugPrint('Trivia: no se pudo guardar el resultado: $error');
      debugPrintStack(stackTrace: stackTrace);
      finished = TriviaFinished(game, save: TriviaSaveStatus.failed);
    }
    if (!ref.mounted) return;
    // Si ya empezo otra partida, no se pisa su estado.
    final current = state;
    if (current is TriviaFinished && identical(current.game, game)) {
      state = finished;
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

/// Logros desbloqueados, leidos de SQLite.
final triviaAchievementsProvider = StreamProvider<Map<Achievement, DateTime>>(
  (ref) => ref.watch(triviaRepositoryProvider).watchAchievements(),
  retry: (retryCount, error) => null,
);

/// Top 10 leido de SQLite; se actualiza solo al guardar una partida.
final triviaRankingProvider = StreamProvider<List<TriviaResult>>(
  (ref) => ref.watch(triviaRepositoryProvider).watchRanking(),
  retry: (retryCount, error) => null,
);

final triviaControllerProvider =
    NotifierProvider<TriviaController, TriviaState>(TriviaController.new);
