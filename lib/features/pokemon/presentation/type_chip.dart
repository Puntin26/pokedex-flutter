import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../l10n/l10n.dart';
import '../domain/pokemon.dart';
import 'catalog_filter_bar.dart' show typeLabel;

/// Chip con el color del tipo. Siempre lleva el nombre: el color acompana,
/// no informa solo (RNF-ACC-05).
class TypeChip extends StatelessWidget {
  const TypeChip({super.key, required this.type, this.compact = false});

  final PokemonType type;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final scheme = typeColorScheme(type.name, Theme.of(context).brightness);
    return Chip(
      label: Text(typeLabel(context.l10n, type)),
      backgroundColor: scheme.primaryContainer,
      labelStyle: TextStyle(color: scheme.onPrimaryContainer),
      side: BorderSide(color: scheme.primary),
      visualDensity: compact ? VisualDensity.compact : null,
    );
  }
}

/// Icono por tipo (Material Icons: el proyecto no trae iconos propios).
IconData typeIcon(String typeName) => switch (typeName) {
  'fire' => Icons.local_fire_department,
  'water' => Icons.water_drop,
  'grass' => Icons.eco,
  'electric' => Icons.bolt,
  'ice' => Icons.ac_unit,
  'fighting' => Icons.sports_mma,
  'poison' => Icons.science,
  'ground' => Icons.terrain,
  'flying' => Icons.air,
  'psychic' => Icons.psychology,
  'bug' => Icons.bug_report,
  'rock' => Icons.landscape,
  'ghost' => Icons.nights_stay,
  'dragon' => Icons.whatshot,
  'dark' => Icons.dark_mode,
  'steel' => Icons.hardware,
  'fairy' => Icons.auto_awesome,
  _ => Icons.circle_outlined,
};

/// Insignia de tipo para fondos de color: icono + nombre en blanco sobre un
/// velo blanco translucido. El nombre siempre va (RNF-ACC-05).
class TypeBadge extends StatelessWidget {
  const TypeBadge({super.key, required this.type});

  final PokemonType type;

  @override
  Widget build(BuildContext context) {
    const white = Color(0xFFFFFFFF);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(typeIcon(type.name), size: 14, color: white),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                typeLabel(context.l10n, type),
                style: Theme.of(context).textTheme.labelMedium
                    ?.copyWith(color: white, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
