import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/home_app_bar.dart';
import '../../../app/home_shell.dart';
import '../../../l10n/l10n.dart';
import '../../pokemon/presentation/detail_labels.dart' show displayName;
import '../../pokemon/presentation/pokemon_image.dart';
import '../../pokemon/presentation/responsive.dart';
import '../domain/trivia_game.dart';
import '../domain/trivia_question.dart';
import '../domain/trivia_result.dart';
import 'achievements_view.dart';
import 'trivia_controller.dart';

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
      TriviaIdle() => _Message(
        icon: Icons.quiz_outlined,
        text: l10n.triviaIntro,
        action: l10n.triviaPlay,
        onAction: controller.start,
        footer: const Column(
          children: [_Ranking(), SizedBox(height: 24), AchievementsList()],
        ),
      ),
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
        _Message(
          icon: Icons.emoji_events_outlined,
          title: l10n.triviaFinished,
          text: [
            l10n.triviaFinalScore(game.score),
            l10n.triviaCorrectCount(game.correctCount, game.questions.length),
            if (save == TriviaSaveStatus.failed) l10n.triviaSaveError,
          ].join('\n'),
          action: l10n.triviaPlayAgain,
          onAction: controller.start,
          footer: Column(
            children: [
              for (final achievement in unlocked)
                AchievementUnlockedCard(achievement: achievement),
              if (unlocked.isNotEmpty) const SizedBox(height: 16),
              _Ranking(highlightId: result?.id),
              const SizedBox(height: 24),
              const AchievementsList(),
            ],
          ),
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

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final question = game.current;
    final answer = game.lastAnswer;
    final revealed = answer != null;
    final name = displayName(question.answer.name);
    final image = PokemonImage(
      // Clave por pregunta: la imagen anterior no se ve mientras carga la nueva.
      key: ValueKey(game.index),
      url: question.answer.imageUrl,
      cacheWidth: 440,
      // Mientras se pregunta, el lector de pantalla no dice el nombre.
      semanticLabel: revealed ? l10n.imageOf(name) : l10n.triviaSilhouette,
      placeholder: const Center(child: Icon(Icons.catching_pokemon, size: 64)),
      fallback: const Center(child: Icon(Icons.help_outline, size: 64)),
    );
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 16,
          children: [
            Text(
              l10n.triviaQuestionProgress(
                game.index + 1,
                game.questions.length,
              ),
              style: theme.textTheme.titleMedium,
            ),
            Text(
              l10n.triviaScore(game.score),
              style: theme.textTheme.titleMedium,
            ),
          ],
        ),
        const SizedBox(height: 8),
        Semantics(
          label: l10n.triviaSecondsLeftSemantics(secondsLeft),
          excludeSemantics: true,
          child: Row(
            children: [
              const Icon(Icons.timer_outlined, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: LinearProgressIndicator(
                  value: secondsLeft / triviaSecondsPerQuestion,
                  minHeight: 8,
                ),
              ),
              const SizedBox(width: 8),
              Text(l10n.triviaSecondsLeft(secondsLeft)),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 220,
          child: revealed
              ? image
              // Silueta: cada pixel visible se pinta negro (RF-TRV-01).
              : ColorFiltered(
                  colorFilter: const ColorFilter.mode(
                    Colors.black,
                    BlendMode.srcIn,
                  ),
                  child: image,
                ),
        ),
        const SizedBox(height: 16),
        for (final option in question.options)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _OptionButton(
              label: displayName(option.name),
              mark: !revealed
                  ? null
                  : question.isCorrect(option)
                  ? _Mark.correct
                  : option.pokemonId == answer.chosen?.pokemonId
                  ? _Mark.wrong
                  : null,
              onPressed: revealed ? null : () => onAnswer(option),
            ),
          ),
        if (answer != null) ...[
          const SizedBox(height: 8),
          Semantics(
            liveRegion: true,
            child: Text(
              answer.isCorrect
                  ? l10n.triviaCorrect(answer.points)
                  : answer.chosen == null
                  ? l10n.triviaTimeUp(name)
                  : l10n.triviaWrong(name),
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: onNext,
            child: Text(game.isLast ? l10n.triviaSeeResult : l10n.triviaNext),
          ),
        ],
      ],
    );
  }
}

enum _Mark { correct, wrong }

class _OptionButton extends StatelessWidget {
  const _OptionButton({
    required this.label,
    required this.mark,
    required this.onPressed,
  });

  final String label;
  final _Mark? mark;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = Theme.of(context).colorScheme;
    // Icono y texto ademas del color: no depende solo del color (RNF-ACC).
    final (icon, color, hint) = switch (mark) {
      _Mark.correct => (
        Icons.check_circle,
        colors.primary,
        l10n.triviaCorrectOption,
      ),
      _Mark.wrong => (Icons.cancel, colors.error, l10n.triviaWrongOption),
      null => (null, null, null),
    };
    return Semantics(
      hint: hint,
      child: OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          disabledForegroundColor: color,
          side: color == null ? null : BorderSide(color: color, width: 2),
        ),
        onPressed: onPressed,
        icon: icon == null ? null : Icon(icon),
        label: Text(label),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({
    required this.icon,
    required this.text,
    required this.action,
    required this.onAction,
    this.title,
    this.footer,
  });

  final IconData icon;
  final String? title;
  final Widget? footer;
  final String text;
  final String action;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56),
            const SizedBox(height: 12),
            if (title != null)
              Text(
                title!,
                style: theme.textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
            Text(text, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(onPressed: onAction, child: Text(action)),
            if (footer != null) ...[const SizedBox(height: 24), footer!],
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
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 480),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(l10n.triviaRanking, style: theme.textTheme.titleMedium),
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
      ),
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

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final detail = l10n.triviaCorrectCount(
      result.correctAnswers,
      result.totalQuestions,
    );
    return ListTile(
      contentPadding: EdgeInsets.zero,
      selected: isNew,
      leading: CircleAvatar(child: Text('$position')),
      title: Text(l10n.triviaFinalScore(result.score)),
      subtitle: Text('$detail · $date'),
      // Texto ademas del resaltado de color.
      trailing: isNew ? Text(l10n.triviaNewResult) : null,
    );
  }
}
