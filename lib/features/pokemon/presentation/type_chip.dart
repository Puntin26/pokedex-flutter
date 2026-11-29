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
