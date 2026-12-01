import '../../../l10n/l10n.dart';
import '../domain/pokemon.dart';
import '../domain/pokemon_detail.dart';
import 'catalog_filter_bar.dart' show typeLabel;

// Formatos del detalle; los textos salen de los .arb (es/en).

/// "rattata-alola" -> "Rattata alola".
String displayName(String name) {
  final words = name.replaceAll('-', ' ');
  return words.isEmpty ? words : words[0].toUpperCase() + words.substring(1);
}

String statLabel(AppLocalizations l10n, PokemonStat stat) =>
    switch (stat.name) {
      'hp' => l10n.statHp,
      'attack' => l10n.statAttack,
      'defense' => l10n.statDefense,
      'special-attack' => l10n.statSpecialAttack,
      'special-defense' => l10n.statSpecialDefense,
      'speed' => l10n.statSpeed,
      _ => displayName(stat.name),
    };

/// Etiqueta corta para las barras de estadisticas (HP, ATK, S.ATK...).
String statShortLabel(AppLocalizations l10n, PokemonStat stat) =>
    switch (stat.name) {
      'hp' => l10n.statShortHp,
      'attack' => l10n.statShortAttack,
      'defense' => l10n.statShortDefense,
      'special-attack' => l10n.statShortSpecialAttack,
      'special-defense' => l10n.statShortSpecialDefense,
      'speed' => l10n.statShortSpeed,
      _ => displayName(stat.name),
    };

/// "#6" -> "#006", como en la Pokedex de los juegos.
String pokedexNumber(int number) => '#${number.toString().padLeft(3, '0')}';

/// "Flame Pokémon" -> "Flame": la columna de categoria es angosta.
String categoryLabel(String? genus) {
  if (genus == null) return '-';
  final short = genus.replaceFirst(RegExp(r'\s*Pok[eé]mon$'), '').trim();
  return short.isEmpty ? genus : short;
}

/// La base mas alta posible en los juegos; el porcentaje se calcula sobre ella.
const maxBaseStat = 255;

int statPercent(PokemonStat stat) =>
    (stat.baseValue * 100 / maxBaseStat).round();

/// Filtros de movimientos de RF-DET-05, en el orden de los chips.
const learnMethods = ['level-up', 'machine', 'tutor', 'egg'];

String learnMethodLabel(AppLocalizations l10n, String method) =>
    switch (method) {
      'level-up' => l10n.methodLevelUp,
      'machine' => l10n.methodMachine,
      'tutor' => l10n.methodTutor,
      'egg' => l10n.methodEgg,
      _ => displayName(method),
    };

/// Trigger principal legible (RF-DET-04): nivel, objeto, intercambio, amistad, hora.
String evolutionTrigger(AppLocalizations l10n, EvolutionStep step) {
  final parts = <String>[];
  switch (step.trigger) {
    case 'level-up':
      if (step.minLevel != null) {
        parts.add(l10n.evolutionLevel(step.minLevel!));
      } else if (step.minHappiness != null) {
        parts.add(l10n.evolutionFriendship(step.minHappiness!));
      } else {
        parts.add(l10n.evolutionLevelUp);
      }
    case 'use-item':
      parts.add(
        l10n.evolutionUseItem(displayName(step.itemName ?? l10n.evolutionItem)),
      );
    case 'trade':
      parts.add(
        step.itemName == null
            ? l10n.evolutionTrade
            : l10n.evolutionTradeWith(displayName(step.itemName!)),
      );
    default:
      parts.add(displayName(step.trigger));
  }
  switch (step.timeOfDay) {
    case 'day':
      parts.add(l10n.evolutionDay);
    case 'night':
      parts.add(l10n.evolutionNight);
    case final String other:
      parts.add(other);
    case null:
      break;
  }
  return parts.join(' ');
}

/// Altura en decimetros y peso en hectogramos (unidades de PokeAPI).
String formatHeight(int? decimeters) =>
    decimeters == null ? '-' : '${(decimeters / 10).toStringAsFixed(1)} m';

String formatWeight(int? hectograms) =>
    hectograms == null ? '-' : '${(hectograms / 10).toStringAsFixed(1)} kg';

String multiplierLabel(double multiplier) => switch (multiplier) {
  4 => 'x4',
  2 => 'x2',
  0.5 => 'x0.5',
  0.25 => 'x0.25',
  _ => 'x0',
};

String typesLabel(AppLocalizations l10n, Pokemon pokemon) =>
    pokemon.types.map((slot) => typeLabel(l10n, slot.type)).join(' / ');

/// Texto para compartir (RF-DET-10).
String shareText(AppLocalizations l10n, Pokemon pokemon) => [
  '#${pokemon.nationalNumber} ${displayName(pokemon.name)}',
  l10n.shareTypes(typesLabel(l10n, pokemon)),
  if (pokemon.baseStatTotal != null)
    l10n.shareBaseTotal(pokemon.baseStatTotal!),
  l10n.shareSource,
].join('\n');
