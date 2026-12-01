import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/home_app_bar.dart';
import '../../../app/home_shell.dart';
import '../../../l10n/l10n.dart';
import '../../pokemon/presentation/detail_labels.dart' show displayName;
import '../../pokemon/presentation/detail_sections.dart' show DetailPill;
import '../../pokemon/presentation/pokemon_image.dart';
import '../../pokemon/presentation/responsive.dart';
import '../domain/achievement.dart';
import '../domain/trivia_game.dart';
import '../domain/trivia_generator.dart';
import '../domain/trivia_question.dart';
import '../domain/trivia_result.dart';
import 'achievements_view.dart';
import 'trivia_controller.dart';
import 'trivia_widgets.dart';

const _white = Color(0xFFFFFFFF);

/// "¿Quien es este Pokemon?" con datos locales (RF-TRV-01/02, OF-09).
class TriviaPage extends ConsumerWidget {
  const TriviaPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final controller = ref.read(triviaControllerProvider.notifier);
    // La pestana vive siempre (IndexedStack): al volver a ella, el aviso de
    // "faltan imagenes" se descarta para contar de nuevo las guardadas.
    ref.listen(homeTabProvider, (previous, tab) {
      if (tab == HomeTab.trivia) controller.dismissUnavailable();
    });
    final body = switch (ref.watch(triviaControllerProvider)) {
      TriviaIdle() => _Lobby(onPlay: controller.start),
      TriviaLoading() => const Center(child: CircularProgressIndicator()),
      TriviaUnavailable(:final available, :final required) => _Message(
        icon: Icons.image_search,
        text: l10n.triviaNotEnough(required, available),
        action: l10n.goToCatalog,
        onAction: () =>
            ref.read(homeTabProvider.notifier).select(HomeTab.catalog),
      ),
      TriviaLoadFailed() => _Message(
        icon: Icons.error_outline,
        text: l10n.triviaLoadError,
        action: l10n.retry,
        onAction: controller.start,
      ),
      TriviaFinished(
        :final game,
        :final save,
        :final result,
        :final unlocked,
      ) =>
        _FinishedView(
          game: game,
          saveFailed: save == TriviaSaveStatus.failed,
          resultId: result?.id,
          unlocked: unlocked.toList(),
          onPlayAgain: controller.start,
        ),
      TriviaPlaying(:final game, :final secondsLeft) => _QuestionView(
        game: game,
        secondsLeft: secondsLeft,
        onAnswer: controller.answer,
        onNext: controller.next,
      ),
    };
    return Scaffold(
      appBar: HomeAppBar(tab: HomeTab.trivia, title: l10n.triviaTitle),
      body: SafeArea(child: ReadableWidth(maxWidth: 640, child: body)),
    );
  }
}

/// Antes de jugar: escenario con la Pokebola misteriosa, reglas, "Jugar",
/// ranking y logros.
class _Lobby extends StatelessWidget {
  const _Lobby({required this.onPlay});

  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    // Pocas piezas fijas (el ranking tiene como mucho 10): todo se construye.
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TriviaStage(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
              child: Column(
                children: [
                  const _MysteryBall(),
                  const SizedBox(height: 16),
                  Semantics(
                    header: true,
                    child: Text(
                      l10n.triviaHeadline,
                      textAlign: TextAlign.center,
                      style: text.headlineSmall?.copyWith(
                        color: _white,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      DetailPill(
                        icon: Icons.help_outline,
                        label: l10n.triviaRuleQuestions(triviaRoundLength),
                      ),
                      DetailPill(
                        icon: Icons.timer_outlined,
                        label: l10n.triviaRuleTime(triviaSecondsPerQuestion),
                      ),
                      DetailPill(icon: Icons.bolt, label: l10n.triviaRuleBonus),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(l10n.triviaIntro, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(56),
            ),
            onPressed: onPlay,
            icon: const Icon(Icons.play_arrow_rounded),
            label: Text(
              l10n.triviaPlay,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 24),
          const _SectionCard(child: _Ranking()),
          const SizedBox(height: 16),
          const _SectionCard(child: AchievementsList()),
        ],
      ),
    );
  }
}

/// Pokebola negra con signo de pregunta: la "silueta" de la portada.
class _MysteryBall extends StatelessWidget {
  const _MysteryBall();

  @override
  Widget build(BuildContext context) {
    final animate = !MediaQuery.disableAnimationsOf(context);
    return ExcludeSemantics(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: animate ? -0.15 : 0, end: 0),
        duration: animate ? const Duration(milliseconds: 900) : Duration.zero,
        curve: Curves.elasticOut,
        builder: (context, turn, child) =>
            Transform.rotate(angle: turn, child: child),
        child: const Stack(
          alignment: Alignment.center,
          children: [
            Icon(Icons.catching_pokemon, size: 120, color: Color(0xFF111111)),
            Icon(Icons.question_mark_rounded, size: 40, color: _white),
          ],
        ),
      ),
    );
  }
}

class _QuestionView extends StatelessWidget {
  const _QuestionView({
    required this.game,
    required this.secondsLeft,
    required this.onAnswer,
    required this.onNext,
  });

  final TriviaGame game;
  final int secondsLeft;
  final ValueChanged<TriviaCandidate> onAnswer;
  final VoidCallback onNext;

  /// Aciertos seguidos hasta ahora (se muestra desde 2).
  int get _streak {
    var streak = 0;
    for (final answer in game.answers.reversed) {
      if (!answer.isCorrect) break;
      streak++;
    }
    return streak;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final question = game.current;
    final answer = game.lastAnswer;
    final revealed = answer != null;
    final name = displayName(question.answer.name);
    final streak = _streak;
    final image = PokemonImage(
      // Clave por pregunta: la imagen anterior no se ve mientras carga la nueva.
      key: ValueKey(game.index),
      url: question.answer.imageUrl,
      cacheWidth: 440,
      // Mientras se pregunta, el lector de pantalla no dice el nombre.
      semanticLabel: revealed ? l10n.imageOf(name) : l10n.triviaSilhouette,
      placeholder: const Center(
        child: Icon(Icons.catching_pokemon, size: 64, color: _white),
      ),
      fallback: const Center(
        child: Icon(Icons.help_outline, size: 64, color: _white),
      ),
    );
    final options = [
      for (final (index, option) in question.options.indexed)
        TriviaOptionTile(
          index: index,
          label: displayName(option.name),
          mark: !revealed
              ? null
              : question.isCorrect(option)
              ? TriviaMark.correct
              : option.pokemonId == answer.chosen?.pokemonId
              ? TriviaMark.wrong
              : null,
          onPressed: revealed ? null : () => onAnswer(option),
        ),
    ];
    // La pregunta se desplaza; el resultado y "Siguiente" quedan fijos abajo
    // para no tener que bajar a buscarlos.
    return LayoutBuilder(
      builder: (context, constraints) {
        // En pantallas bajas el escenario se achica y caben las opciones.
        final stageHeight = (constraints.maxHeight * 0.3).clamp(160.0, 260.0);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        Text(
                          l10n.triviaQuestionProgress(
                            game.index + 1,
                            game.questions.length,
                          ),
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          children: [
                            if (streak >= 2)
                              TriviaPopIn(
                                key: ValueKey(streak),
                                child: TriviaPill(
                                  icon: Icons.local_fire_department,
                                  text: l10n.triviaStreak(streak),
                                  color: const Color(0xFFE65100),
                                ),
                              ),
                            TriviaPill(
                              icon: Icons.star_rounded,
                              text: l10n.triviaScore(game.score),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TriviaProgressBar(game: game),
                    const SizedBox(height: 16),
                    TriviaStage(
                      child: SizedBox(
                        height: stageHeight,
                        child: Stack(
                          children: [
                            Positioned.fill(
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  24,
                                  24,
                                  24,
                                  40,
                                ),
                                child: revealed
                                    // Al revelar, el Pokemon aparece con un rebote.
                                    ? TriviaPopIn(
                                        key: ValueKey(game.index),
                                        child: image,
                                      )
                                    // Silueta: cada pixel visible se pinta negro (RF-TRV-01).
                                    : ColorFiltered(
                                        colorFilter: const ColorFilter.mode(
                                          Color(0xFF111111),
                                          BlendMode.srcIn,
                                        ),
                                        child: image,
                                      ),
                              ),
                            ),
                            Positioned(
                              top: 12,
                              right: 12,
                              child: TriviaTimerRing(secondsLeft: secondsLeft),
                            ),
                            if (revealed)
                              Positioned(
                                left: 16,
                                right: 16,
                                bottom: 12,
                                child: Center(
                                  child: TriviaPopIn(
                                    child: DecoratedBox(
                                      decoration: BoxDecoration(
                                        color: _white,
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 16,
                                          vertical: 6,
                                        ),
                                        child: Text(
                                          l10n.triviaReveal(name),
                                          textAlign: TextAlign.center,
                                          style: theme.textTheme.titleMedium
                                              ?.copyWith(
                                                color: triviaStageColor(),
                                                fontWeight: FontWeight.w900,
                                              ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Dos columnas si hay espacio; en telefonos, una debajo de otra.
                    LayoutBuilder(
                      builder: (context, constraints) {
                        if (constraints.maxWidth < 520) {
                          return Column(
                            children: [
                              for (final option in options)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: option,
                                ),
                            ],
                          );
                        }
                        return Column(
                          children: [
                            for (var i = 0; i < options.length; i += 2)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: IntrinsicHeight(
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      Expanded(child: options[i]),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: i + 1 < options.length
                                            ? options[i + 1]
                                            : const SizedBox.shrink(),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
            if (answer != null)
              _AnswerPanel(
                maxHeight: constraints.maxHeight * 0.6,
                feedback: _Feedback(
                  kind: answer.isCorrect
                      ? _FeedbackKind.correct
                      : answer.chosen == null
                      ? _FeedbackKind.timeUp
                      : _FeedbackKind.wrong,
                  text: answer.isCorrect
                      ? l10n.triviaCorrect(answer.points)
                      : answer.chosen == null
                      ? l10n.triviaTimeUp(name)
                      : l10n.triviaWrong(name),
                ),
                next: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                  ),
                  onPressed: onNext,
                  icon: Icon(
                    game.isLast
                        ? Icons.emoji_events
                        : Icons.arrow_forward_rounded,
                  ),
                  label: Text(
                    game.isLast ? l10n.triviaSeeResult : l10n.triviaNext,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Panel fijo abajo con el resultado de la pregunta y "Siguiente": sube al
/// responder y el boton siempre se ve sin desplazar. Si la pantalla es muy
/// baja (telefono acostado, texto grande), solo el mensaje se desplaza.
class _AnswerPanel extends StatelessWidget {
  const _AnswerPanel({
    required this.feedback,
    required this.next,
    required this.maxHeight,
  });

  final Widget feedback;
  final Widget next;
  final double maxHeight;

  @override
  Widget build(BuildContext context) {
    final animate = !MediaQuery.disableAnimationsOf(context);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: animate ? 0 : 1, end: 1),
      duration: animate ? const Duration(milliseconds: 280) : Duration.zero,
      curve: Curves.easeOutCubic,
      // Sube un poco, sin transparencia: desde el primer cuadro se lee con
      // contraste completo y el boton se puede tocar.
      builder: (context, progress, child) => FractionalTranslation(
        translation: Offset(0, 0.15 * (1 - progress)),
        child: child,
      ),
      child: Material(
        color: Theme.of(context).colorScheme.surfaceContainer,
        elevation: 8,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxHeight),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Solo el mensaje se desplaza si no cabe; el boton nunca.
                Flexible(child: SingleChildScrollView(child: feedback)),
                const SizedBox(height: 12),
                next,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

enum _FeedbackKind { correct, wrong, timeUp }

/// Resultado de la pregunta con icono propio, ademas del color.
class _Feedback extends StatelessWidget {
  const _Feedback({required this.kind, required this.text});

  final _FeedbackKind kind;
  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (icon, color) = switch (kind) {
      _FeedbackKind.correct => (Icons.celebration, triviaCorrectColor(context)),
      _FeedbackKind.wrong => (Icons.sentiment_dissatisfied, scheme.error),
      _FeedbackKind.timeUp => (Icons.hourglass_bottom, scheme.error),
    };
    return Semantics(
      liveRegion: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Icon(icon, color: color, size: 28),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  text,
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Fin de partida: trofeo, estrellas, puntaje y estadisticas; luego logros
/// nuevos, "Jugar otra vez", ranking y todos los logros.
class _FinishedView extends StatelessWidget {
  const _FinishedView({
    required this.game,
    required this.saveFailed,
    required this.resultId,
    required this.unlocked,
    required this.onPlayAgain,
  });

  final TriviaGame game;
  final bool saveFailed;
  final int? resultId;
  final List<Achievement> unlocked;
  final VoidCallback onPlayAgain;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final total = game.questions.length;
    // Pocas piezas fijas (el ranking tiene como mucho 10): todo se construye.
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TriviaStage(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
              child: Column(
                children: [
                  const TriviaPopIn(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Color(0xFFFFD54F),
                      ),
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Icon(
                          Icons.emoji_events,
                          size: 56,
                          color: Color(0xFF5D4037),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Semantics(
                    header: true,
                    child: Text(
                      l10n.triviaFinished,
                      textAlign: TextAlign.center,
                      style: text.headlineSmall?.copyWith(
                        color: _white,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TriviaStarRating(
                    stars: triviaStars(game.correctCount, total),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.triviaFinalScore(game.score),
                    textAlign: TextAlign.center,
                    style: text.displaySmall?.copyWith(
                      color: _white,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _StatCard(
                  icon: Icons.check_circle_outline,
                  text: l10n.triviaCorrectCount(game.correctCount, total),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  icon: Icons.local_fire_department,
                  text: l10n.triviaBestStreak(game.bestStreak),
                ),
              ),
            ],
          ),
          if (saveFailed) ...[
            const SizedBox(height: 12),
            Text(
              l10n.triviaSaveError,
              textAlign: TextAlign.center,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
          const SizedBox(height: 16),
          for (final achievement in unlocked)
            AchievementUnlockedCard(achievement: achievement),
          if (unlocked.isNotEmpty) const SizedBox(height: 8),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(56),
            ),
            onPressed: onPlayAgain,
            icon: const Icon(Icons.replay_rounded),
            label: Text(
              l10n.triviaPlayAgain,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 24),
          _SectionCard(child: _Ranking(highlightId: resultId)),
          const SizedBox(height: 16),
          const _SectionCard(child: AchievementsList()),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Icon(icon, color: scheme.primary),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                text,
                style: Theme.of(context).textTheme.titleSmall
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tarjeta suave para agrupar ranking y logros. Es Material para que el
/// resaltado de la partida nueva (ListTile) se pinte sobre ella.
class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      child: Padding(padding: const EdgeInsets.all(16), child: child),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({
    required this.icon,
    required this.text,
    required this.action,
    required this.onAction,
  });

  final IconData icon;
  final String text;
  final String action;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox.square(
              dimension: 140,
              child: TriviaStage(
                child: Center(child: Icon(icon, size: 56, color: _white)),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              text,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 16),
            FilledButton(onPressed: onAction, child: Text(action)),
          ],
        ),
      ),
    );
  }
}

/// Ranking local top 10 (RF-TRV-03); [highlightId] marca la partida recien
/// guardada.
class _Ranking extends ConsumerWidget {
  const _Ranking({this.highlightId});

  final int? highlightId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final results = ref.watch(triviaRankingProvider);
    final dates = DateFormat.yMd(
      Localizations.localeOf(context).toLanguageTag(),
    ).add_Hm();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Row(
            children: [
              Icon(Icons.leaderboard_rounded, color: theme.colorScheme.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.triviaRanking,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        switch (results) {
          AsyncData(:final value) when value.isEmpty => Text(
            l10n.triviaRankingEmpty,
          ),
          AsyncData(:final value) => Column(
            children: [
              for (final (index, result) in value.indexed)
                _RankingRow(
                  position: index + 1,
                  result: result,
                  date: dates.format(result.playedAt.toLocal()),
                  isNew: result.id == highlightId,
                ),
            ],
          ),
          AsyncError() => Text(l10n.triviaRankingError),
          _ => const LinearProgressIndicator(),
        },
      ],
    );
  }
}

class _RankingRow extends StatelessWidget {
  const _RankingRow({
    required this.position,
    required this.result,
    required this.date,
    required this.isNew,
  });

  final int position;
  final TriviaResult result;
  final String date;
  final bool isNew;

  // Oro, plata y bronce para el podio; el numero siempre se ve.
  static const _medals = [
    Color(0xFFFFD54F),
    Color(0xFFCFD8DC),
    Color(0xFFFFAB91),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final detail = l10n.triviaCorrectCount(
      result.correctAnswers,
      result.totalQuestions,
    );
    final medal = position <= _medals.length ? _medals[position - 1] : null;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 8),
      selected: isNew,
      selectedTileColor: scheme.primary.withValues(alpha: 0.08),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      leading: CircleAvatar(
        backgroundColor: medal ?? scheme.surfaceContainerHighest,
        foregroundColor: medal == null
            ? scheme.onSurfaceVariant
            : const Color(0xFF3E2723),
        child: Text(
          '$position',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      title: Text(
        l10n.triviaFinalScore(result.score),
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      subtitle: Text('$detail · $date'),
      // Texto ademas del resaltado de color.
      trailing: isNew
          ? DecoratedBox(
              decoration: BoxDecoration(
                color: scheme.primary,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                child: Text(
                  l10n.triviaNewResult,
                  style: TextStyle(
                    color: scheme.onPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            )
          : null,
    );
  }
}
