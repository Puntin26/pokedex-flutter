import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../l10n/l10n.dart';
import '../domain/trivia_game.dart';

// Piezas visuales de la trivia, inspiradas en el segmento "¿Quien es ese
// Pokemon?": escenario azul con rayos, reloj circular y opciones con letra.

const _white = Color(0xFFFFFFFF);

/// Azul del escenario; oscurecido para que el texto blanco cumpla AA.
Color triviaStageColor() => immersiveTypeColor('water');

/// Rayos que salen del centro, como el fondo del programa de TV.
class TriviaSunburst extends StatelessWidget {
  const TriviaSunburst({super.key, this.rays = 18});

  final int rays;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      painter: _SunburstPainter(rays, _white.withValues(alpha: 0.09)),
      child: const SizedBox.expand(),
    ),
  );
}

class _SunburstPainter extends CustomPainter {
  _SunburstPainter(this.rays, this.color);

  final int rays;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    // Largo suficiente para llegar a las esquinas.
    final reach = size.longestSide;
    final paint = Paint()..color = color;
    final step = 2 * math.pi / rays;
    for (var i = 0; i < rays; i += 2) {
      final start = i * step;
      final path = Path()
        ..moveTo(center.dx, center.dy)
        ..lineTo(
          center.dx + reach * math.cos(start),
          center.dy + reach * math.sin(start),
        )
        ..lineTo(
          center.dx + reach * math.cos(start + step),
          center.dy + reach * math.sin(start + step),
        )
        ..close();
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(_SunburstPainter oldDelegate) =>
      oldDelegate.rays != rays || oldDelegate.color != color;
}

/// Tarjeta azul con rayos donde ocurre la accion (silueta, trofeo...).
class TriviaStage extends StatelessWidget {
  const TriviaStage({super.key, required this.child, this.minHeight = 0});

  final Widget child;
  final double minHeight;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: triviaStageColor(),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: minHeight),
        child: Stack(
          children: [
            const Positioned.fill(child: TriviaSunburst()),
            child,
          ],
        ),
      ),
    );
  }
}

/// Reloj circular: el aro se vacia y cambia de color al acercarse a cero.
/// El color acompana al numero, que siempre esta (RNF-ACC-05).
class TriviaTimerRing extends StatelessWidget {
  const TriviaTimerRing({super.key, required this.secondsLeft});

  final int secondsLeft;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final color = secondsLeft <= 3
        ? const Color(0xFFFF8A80)
        : secondsLeft <= 5
        ? const Color(0xFFFFD54F)
        : _white;
    return Semantics(
      label: l10n.triviaSecondsLeftSemantics(secondsLeft),
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: 64,
        child: Stack(
          fit: StackFit.expand,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF000000).withValues(alpha: 0.25),
              ),
            ),
            CircularProgressIndicator(
              value: secondsLeft / triviaSecondsPerQuestion,
              strokeWidth: 5,
              color: color,
              backgroundColor: _white.withValues(alpha: 0.2),
            ),
            Center(
              child: Padding(
                padding: const EdgeInsets.all(8),
                // Con texto grande se reduce para quedar dentro del aro.
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    l10n.triviaSecondsLeft(secondsLeft),
                    style: const TextStyle(
                      color: _white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Un segmento por pregunta: verde si acerto, rojo si no, la actual resaltada.
/// Es decorativo: el texto "Pregunta N de M" dice lo mismo.
class TriviaProgressBar extends StatelessWidget {
  const TriviaProgressBar({super.key, required this.game});

  final TriviaGame game;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: Row(
        children: [
          for (var i = 0; i < game.questions.length; i++)
            Expanded(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                height: 6,
                margin: const EdgeInsets.symmetric(horizontal: 2),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(3),
                  color: i < game.answers.length
                      ? (game.answers[i].isCorrect
                            ? triviaCorrectColor(context)
                            : scheme.error)
                      : i == game.index
                      ? scheme.primary
                      : scheme.surfaceContainerHighest,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Verde de "correcto" legible sobre la superficie en ambos temas.
Color triviaCorrectColor(BuildContext context) =>
    Theme.of(context).brightness == Brightness.light
    ? const Color(0xFF1B5E20)
    : const Color(0xFF81C784);

/// Pastilla con icono y texto (puntos, racha).
class TriviaPill extends StatelessWidget {
  const TriviaPill({
    super.key,
    required this.icon,
    required this.text,
    this.color,
  });

  final IconData icon;
  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final accent = color ?? scheme.primary;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: accent),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                text,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: scheme.onSurface,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Estado de una opcion ya revelada.
enum TriviaMark { correct, wrong }

/// Colores de las letras A-D, uno por posicion (como en los concursos).
const _letterTypes = ['fire', 'water', 'electric', 'grass'];

/// Opcion de respuesta: letra de color, nombre y, al revelar, la marca.
/// Icono y texto ademas del color: no depende solo del color (RNF-ACC).
class TriviaOptionTile extends StatelessWidget {
  const TriviaOptionTile({
    super.key,
    required this.index,
    required this.label,
    required this.mark,
    required this.onPressed,
  });

  final int index;
  final String label;
  final TriviaMark? mark;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final green = triviaCorrectColor(context);
    final (icon, color, hint) = switch (mark) {
      TriviaMark.correct => (
        Icons.check_circle,
        green,
        l10n.triviaCorrectOption,
      ),
      TriviaMark.wrong => (Icons.cancel, scheme.error, l10n.triviaWrongOption),
      null => (null, null, null),
    };
    final letterColor = immersiveTypeColor(
      _letterTypes[index % _letterTypes.length],
    );
    return Semantics(
      hint: hint,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(60),
          padding: const EdgeInsets.fromLTRB(10, 10, 14, 10),
          alignment: Alignment.centerLeft,
          foregroundColor: scheme.onSurface,
          disabledForegroundColor: color,
          backgroundColor: color?.withValues(alpha: 0.12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          side: BorderSide(
            color: color ?? scheme.outlineVariant,
            width: color == null ? 1 : 2,
          ),
        ),
        onPressed: onPressed,
        child: Row(
          children: [
            // La letra es decoracion: el lector lee el nombre.
            ExcludeSemantics(
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 200),
                // Tras revelar, las opciones no marcadas pasan a segundo plano.
                opacity: onPressed == null && mark == null ? 0.4 : 1,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: letterColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: SizedBox.square(
                    dimension: 38,
                    child: Center(
                      child: Text(
                        String.fromCharCode(0x41 + index),
                        style: const TextStyle(
                          color: _white,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
            if (icon != null) Icon(icon, color: color),
          ],
        ),
      ),
    );
  }
}

/// Tres estrellas segun la proporcion de aciertos.
int triviaStars(int correct, int total) {
  if (total == 0) return 0;
  final ratio = correct / total;
  if (ratio >= 0.9) return 3;
  if (ratio >= 0.6) return 2;
  if (ratio >= 0.3) return 1;
  return 0;
}

/// Estrellas que aparecen una tras otra (sin animar si se reducen).
class TriviaStarRating extends StatelessWidget {
  const TriviaStarRating({super.key, required this.stars});

  final int stars;

  @override
  Widget build(BuildContext context) {
    final animate = !MediaQuery.disableAnimationsOf(context);
    return Semantics(
      label: context.l10n.triviaStars(stars),
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < 3; i++)
            TweenAnimationBuilder<double>(
              tween: Tween(begin: animate ? 0 : 1, end: 1),
              duration: animate
                  ? Duration(milliseconds: 400 + i * 200)
                  : Duration.zero,
              curve: Curves.elasticOut,
              builder: (context, scale, child) =>
                  Transform.scale(scale: scale, child: child),
              child: Icon(
                i < stars ? Icons.star_rounded : Icons.star_outline_rounded,
                size: i == 1 ? 52 : 40,
                color: i < stars
                    ? const Color(0xFFFFD54F)
                    : _white.withValues(alpha: 0.6),
              ),
            ),
        ],
      ),
    );
  }
}

/// Entrada con rebote para lo que aparece al revelar o terminar.
class TriviaPopIn extends StatelessWidget {
  const TriviaPopIn({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final animate = !MediaQuery.disableAnimationsOf(context);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: animate ? 0.7 : 1, end: 1),
      duration: animate ? const Duration(milliseconds: 450) : Duration.zero,
      curve: Curves.easeOutBack,
      builder: (context, scale, child) =>
          Transform.scale(scale: scale, child: child),
      child: child,
    );
  }
}
