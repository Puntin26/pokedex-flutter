import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../domain/achievement.dart';
import 'trivia_controller.dart';

String achievementTitle(AppLocalizations l10n, Achievement achievement) =>
    switch (achievement) {
      Achievement.firstGame => l10n.achievementFirstGame,
      Achievement.tenGames => l10n.achievementTenGames,
      Achievement.fiftyGames => l10n.achievementFiftyGames,
      Achievement.score100 => l10n.achievementScore100,
      Achievement.perfectGame => l10n.achievementPerfectGame,
    };

// Los numeros salen de las constantes: el texto sigue al umbral real.
String achievementHint(AppLocalizations l10n, Achievement achievement) =>
    switch (achievement) {
      Achievement.firstGame => l10n.achievementFirstGameHint,
      Achievement.tenGames => l10n.achievementTenGamesHint(tenGamesThreshold),
      Achievement.fiftyGames => l10n.achievementFiftyGamesHint(
        fiftyGamesThreshold,
      ),
      Achievement.score100 => l10n.achievementScore100Hint(score100Threshold),
      Achievement.perfectGame => l10n.achievementPerfectGameHint(
        perfectStreakThreshold,
      ),
    };

IconData achievementIcon(Achievement achievement) => switch (achievement) {
  Achievement.firstGame => Icons.flag,
  Achievement.tenGames => Icons.repeat,
  Achievement.fiftyGames => Icons.military_tech,
  Achievement.score100 => Icons.stars,
  Achievement.perfectGame => Icons.workspace_premium,
};

/// Todos los logros: desbloqueados con su fecha, el resto con candado
/// (RF-TRV-04). Estado con icono y texto, no solo con color.
class AchievementsList extends ConsumerWidget {
  const AchievementsList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final unlocked =
        ref.watch(triviaAchievementsProvider).value ??
        const <Achievement, DateTime>{};
    final dates = DateFormat.yMd(
      Localizations.localeOf(context).toLanguageTag(),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            l10n.achievementsTitle(unlocked.length, Achievement.values.length),
            style: theme.textTheme.titleMedium,
          ),
        ),
        for (final achievement in Achievement.values)
          _AchievementTile(
            achievement: achievement,
            status: switch (unlocked[achievement]) {
              final DateTime at => l10n.achievementUnlockedOn(
                dates.format(at.toLocal()),
              ),
              null => l10n.achievementLocked,
            },
            isUnlocked: unlocked.containsKey(achievement),
          ),
      ],
    );
  }
}

class _AchievementTile extends StatelessWidget {
  const _AchievementTile({
    required this.achievement,
    required this.status,
    required this.isUnlocked,
  });

  final Achievement achievement;
  final String status;
  final bool isUnlocked;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = Theme.of(context).colorScheme;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        // Dorado como el trofeo; bloqueado, gris con candado.
        backgroundColor: isUnlocked
            ? const Color(0xFFFFD54F)
            : colors.surfaceContainerHighest,
        foregroundColor: isUnlocked
            ? const Color(0xFF5D4037)
            : colors.onSurfaceVariant,
        child: Icon(
          isUnlocked ? achievementIcon(achievement) : Icons.lock_outline,
        ),
      ),
      title: Text(achievementTitle(l10n, achievement)),
      subtitle: Text('${achievementHint(l10n, achievement)}\n$status'),
      isThreeLine: true,
    );
  }
}

/// Aviso animado de un logro recien desbloqueado al terminar la partida.
class AchievementUnlockedCard extends StatelessWidget {
  const AchievementUnlockedCard({super.key, required this.achievement});

  final Achievement achievement;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = Theme.of(context).colorScheme;
    // Respeta "reducir animaciones" del sistema.
    final animate = !MediaQuery.disableAnimationsOf(context);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: animate ? 0.6 : 1, end: 1),
      duration: animate ? const Duration(milliseconds: 450) : Duration.zero,
      curve: Curves.elasticOut,
      builder: (context, scale, child) =>
          Transform.scale(scale: scale, child: child),
      child: Semantics(
        liveRegion: true,
        child: Card(
          color: colors.tertiaryContainer,
          child: ListTile(
            textColor: colors.onTertiaryContainer,
            iconColor: colors.onTertiaryContainer,
            leading: Icon(achievementIcon(achievement), size: 36),
            title: Text(l10n.achievementUnlockedBanner),
            subtitle: Text(achievementTitle(l10n, achievement)),
          ),
        ),
      ),
    );
  }
}
