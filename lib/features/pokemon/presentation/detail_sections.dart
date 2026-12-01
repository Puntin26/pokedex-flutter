import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../domain/move_query.dart';
import '../domain/pokemon.dart';
import '../domain/pokemon_detail.dart';
import '../domain/type_matchups.dart';
import 'catalog_filter_bar.dart' show generationLabel, typeLabel;
import 'detail_labels.dart';
import 'pokemon_detail_providers.dart';
import 'pokemon_image.dart';
import 'type_chip.dart';

// Secciones del detalle inmersivo: todo vive sobre el color del tipo, con el
// tema de immersiveTheme (texto blanco, chips invertidos).

const _white = Color(0xFFFFFFFF);
Color _whiteAlpha(double alpha) => _white.withValues(alpha: alpha);

/// Bloque con titulo; el titulo es encabezado para lectores de pantalla.
class DetailSection extends StatelessWidget {
  const DetailSection({super.key, required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(
              title,
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}

/// Etiqueta con borde blanco semitransparente (tipos, region).
class DetailPill extends StatelessWidget {
  const DetailPill({super.key, required this.label, this.icon});

  final String label;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: _whiteAlpha(0.15),
        border: Border.all(color: _whiteAlpha(0.6)),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 16, color: _white),
              const SizedBox(width: 4),
            ],
            Flexible(
              child: Text(
                label,
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(color: _white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Identidad (RF-DET-01), formas (RF-DET-08), shiny (RF-DET-09) y region.
/// Numero, nombre y tipos a la izquierda; la imagen grande a la derecha.
class DetailHeader extends StatelessWidget {
  const DetailHeader({
    super.key,
    required this.detail,
    required this.heroTag,
    required this.showShiny,
    required this.onToggleShiny,
    required this.onSelectForm,
  });

  final PokemonDetail detail;
  final Object heroTag;
  final bool showShiny;
  final VoidCallback onToggleShiny;
  final ValueChanged<Pokemon> onSelectForm;

  @override
  Widget build(BuildContext context) {
    final pokemon = detail.pokemon;
    final shiny = pokemon.shinyImageUrl;
    final url = showShiny && shiny != null ? shiny : pokemon.imageUrl;
    final generation = pokemon.species?.generation;
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        // La imagen ocupa casi la mitad: grande en telefonos, con tope en tablets.
        final imageSize = (constraints.maxWidth * 0.48).clamp(120.0, 280.0);
        return Stack(
          children: [
            // Formas decorativas: dan profundidad sin tapar contenido.
            Positioned(
              right: -imageSize * 0.25,
              top: -imageSize * 0.1,
              child: _Circle(size: imageSize * 1.3, alpha: 0.1),
            ),
            Positioned(
              right: imageSize * 0.75,
              top: imageSize * 0.85,
              child: _Circle(size: imageSize * 0.35, alpha: 0.08),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 12, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              pokedexNumber(pokemon.nationalNumber),
                              style: text.titleMedium?.copyWith(
                                color: _whiteAlpha(0.85),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Semantics(
                              header: true,
                              child: Text(
                                displayName(pokemon.name),
                                style: text.headlineMedium?.copyWith(
                                  color: _white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                for (final slot in pokemon.types)
                                  DetailPill(label: typeLabel(l10n, slot.type)),
                                if (generation != null)
                                  DetailPill(
                                    icon: Icons.public,
                                    label: generationLabel(generation),
                                  ),
                              ],
                            ),
                            if (shiny != null) ...[
                              const SizedBox(height: 4),
                              FilterChip(
                                avatar: const Icon(
                                  Icons.auto_awesome,
                                  size: 18,
                                ),
                                label: Text(l10n.shiny),
                                tooltip: showShiny
                                    ? l10n.showNormal
                                    : l10n.showShiny,
                                selected: showShiny,
                                onSelected: (_) => onToggleShiny(),
                              ),
                            ],
                          ],
                        ),
                      ),
                      Hero(
                        tag: heroTag,
                        child: SizedBox.square(
                          dimension: imageSize,
                          child: PokemonImage(
                            key: ValueKey(url),
                            url: url,
                            cacheWidth: (imageSize * 2).round(),
                            semanticLabel: showShiny
                                ? l10n.shinyImageOf(displayName(pokemon.name))
                                : l10n.imageOf(displayName(pokemon.name)),
                            placeholder: Center(
                              child: Icon(
                                Icons.image_outlined,
                                size: 48,
                                color: _whiteAlpha(0.85),
                                semanticLabel: l10n.loadingImage,
                              ),
                            ),
                            fallback: Center(
                              child: Icon(
                                Icons.image_not_supported_outlined,
                                size: 48,
                                color: _whiteAlpha(0.85),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (detail.forms.length > 1) ...[
                    Text(l10n.forms, style: text.labelLarge),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        for (final form in detail.forms)
                          ChoiceChip(
                            label: Text(displayName(form.name)),
                            selected: form.id == pokemon.id,
                            onSelected: form.id == pokemon.id
                                ? null
                                : (_) => onSelectForm(form),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Circle extends StatelessWidget {
  const _Circle({required this.size, required this.alpha});

  final double size;
  final double alpha;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: _whiteAlpha(alpha),
      ),
    ),
  );
}

/// Pestaña Detalles: altura, peso, categoria y habilidades en columnas,
/// la descripcion de la especie y, debajo, el resto de RF-DET-03/06/07.
class DetailsTab extends StatelessWidget {
  const DetailsTab({super.key, required this.detail});

  final PokemonDetail detail;

  @override
  Widget build(BuildContext context) {
    final pokemon = detail.pokemon;
    final l10n = context.l10n;
    final abilities = [
      for (final entry in detail.abilities)
        if (!entry.isHidden) displayName(entry.ability.name),
    ];
    final description =
        detail.flavorText ??
        (detail.hasFullDetail ? l10n.noDescription : l10n.shownAfterDetail);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Fact(label: l10n.height, value: formatHeight(pokemon.height)),
              _Fact(label: l10n.weight, value: formatWeight(pokemon.weight)),
              _Fact(label: l10n.category, value: categoryLabel(detail.genus)),
              _Fact(
                label: l10n.abilities,
                value: abilities.isEmpty ? '-' : abilities.join('\n'),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
          child: Text(
            description,
            style: Theme.of(context).textTheme.bodyLarge
                ?.copyWith(color: _white, height: 1.6),
          ),
        ),
        AbilitiesSection(abilities: detail.abilities),
        MatchupsSection(pokemon: pokemon),
        MetadataSection(detail: detail),
      ],
    );
  }
}

/// Etiqueta arriba en blanco suave y valor debajo en blanco solido.
class _Fact extends StatelessWidget {
  const _Fact({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.only(right: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: text.labelMedium?.copyWith(color: _whiteAlpha(0.85)),
            ),
            const SizedBox(height: 6),
            Text(
              value,
              style: text.bodyMedium?.copyWith(
                color: _white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Barras con valor y porcentaje, mas el total (RF-DET-02).
class StatsSection extends StatelessWidget {
  const StatsSection({super.key, required this.detail});

  final PokemonDetail detail;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    if (detail.stats.isEmpty) {
      return DetailSection(
        title: l10n.baseStats,
        child: Text(l10n.shownAfterDetail),
      );
    }
    final total = detail.stats.fold<int>(
      0,
      (sum, stat) => sum + stat.baseValue,
    );
    return DetailSection(
      title: l10n.baseStats,
      child: Column(
        children: [
          for (final stat in detail.stats)
            Semantics(
              label: l10n.statSemantics(
                statLabel(l10n, stat),
                stat.baseValue,
                statPercent(stat),
              ),
              excludeSemantics: true,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    SizedBox(
                      width: 64,
                      child: Text(
                        statShortLabel(l10n, stat),
                        style: text.labelLarge?.copyWith(
                          color: _white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 36,
                      child: Text(
                        '${stat.baseValue}',
                        textAlign: TextAlign.end,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: LinearProgressIndicator(
                        value: stat.baseValue / maxBaseStat,
                        minHeight: 12,
                        color: _white,
                        backgroundColor: _whiteAlpha(0.3),
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    SizedBox(
                      width: 48,
                      child: Text(
                        '${statPercent(stat)}%',
                        textAlign: TextAlign.end,
                        style: text.bodySmall?.copyWith(
                          color: _whiteAlpha(0.85),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              l10n.statTotal(total),
              style: text.titleSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}

/// Nombre, "Oculta" y efecto resumido (RF-DET-03).
class AbilitiesSection extends StatelessWidget {
  const AbilitiesSection({super.key, required this.abilities});

  final List<PokemonAbility> abilities;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return DetailSection(
      title: l10n.abilities,
      child: abilities.isEmpty
          ? Text(l10n.noAbilities)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final entry in abilities)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              displayName(entry.ability.name),
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                            if (entry.isHidden)
                              DetailPill(label: l10n.hiddenAbility),
                          ],
                        ),
                        if (entry.ability.effectSummary != null)
                          Text(
                            summarizeEffect(entry.ability.effectSummary!),
                            style: TextStyle(color: _whiteAlpha(0.85)),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
    );
  }
}

/// Debilidades, resistencias e inmunidades (RF-DET-06).
class MatchupsSection extends ConsumerWidget {
  const MatchupsSection({super.key, required this.pokemon});

  final Pokemon pokemon;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chart = ref.watch(typeChartProvider).value;
    final matchups = chart == null
        ? null
        : TypeMatchups.forDefender(
            [for (final slot in pokemon.types) slot.type],
            chart.rows,
            chart.types,
          );
    final l10n = context.l10n;
    if (matchups == null || matchups.isEmpty) {
      return DetailSection(
        title: l10n.matchups,
        child: Text(l10n.shownAfterTypeChart),
      );
    }
    return DetailSection(
      title: l10n.matchups,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final multiplier in TypeMatchups.displayOrder)
            if (matchups.typesWith(multiplier).isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 56,
                      child: Text(
                        multiplierLabel(multiplier),
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                    ),
                    Expanded(
                      child: Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          for (final type in matchups.typesWith(multiplier))
                            TypeChip(type: type, compact: true),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
        ],
      ),
    );
  }
}

/// Un paso por fila: [origen] -> condicion -> [evolucion]. Varias filas con
/// el mismo origen son las ramas (RF-DET-04).
class EvolutionSection extends StatelessWidget {
  const EvolutionSection({
    super.key,
    required this.detail,
    required this.onOpen,
  });

  final PokemonDetail detail;
  final ValueChanged<int> onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (!detail.hasFullDetail && detail.evolutions.isEmpty) {
      return DetailSection(
        title: l10n.evolutions,
        child: Text(l10n.shownAfterDetail),
      );
    }
    if (detail.evolutions.isEmpty) {
      return DetailSection(
        title: l10n.evolutions,
        child: Text(l10n.noEvolution),
      );
    }
    final members = {
      for (final member in detail.evolutionMembers) member.speciesId: member,
    };
    Widget member(int speciesId) => _EvolutionMember(
      speciesId: speciesId,
      member: members[speciesId],
      isCurrent: speciesId == detail.pokemon.species?.id,
      onOpen: onOpen,
    );

    return DetailSection(
      title: l10n.evolutions,
      child: Column(
        children: [
          for (final step in detail.evolutions)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  Expanded(child: member(step.fromSpeciesId)),
                  Expanded(
                    child: Column(
                      children: [
                        const Icon(Icons.arrow_forward, color: _white),
                        const SizedBox(height: 4),
                        Text(
                          evolutionTrigger(l10n, step),
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: _whiteAlpha(0.85)),
                        ),
                      ],
                    ),
                  ),
                  Expanded(child: member(step.toSpeciesId)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Imagen y nombre; tocarlo abre su detalle si esta guardado.
class _EvolutionMember extends StatelessWidget {
  const _EvolutionMember({
    required this.speciesId,
    required this.member,
    required this.isCurrent,
    required this.onOpen,
  });

  final int speciesId;
  final EvolutionMember? member;
  final bool isCurrent;
  final ValueChanged<int> onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final name = displayName(member?.name ?? '#$speciesId');
    final pokemonId = member?.pokemonId;
    final canOpen = pokemonId != null && !isCurrent;
    final content = Padding(
      padding: const EdgeInsets.all(4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _whiteAlpha(isCurrent ? 0.25 : 0.12),
            ),
            child: SizedBox.square(
              dimension: 80,
              child: PokemonImage(
                url: member?.imageUrl,
                cacheWidth: 160,
                semanticLabel: l10n.imageOf(name),
                placeholder: const SizedBox.shrink(),
                fallback: Icon(
                  Icons.catching_pokemon,
                  size: 40,
                  color: _whiteAlpha(0.85),
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            name,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: _white,
              fontWeight: isCurrent ? FontWeight.bold : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
    return Semantics(
      label: isCurrent ? l10n.currentPokemon(name) : name,
      button: canOpen,
      excludeSemantics: true,
      child: Tooltip(
        message: pokemonId == null ? l10n.notStored : l10n.openDetail,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: canOpen ? () => onOpen(pokemonId) : null,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
            child: content,
          ),
        ),
      ),
    );
  }
}

/// Egg groups y cantidad de juegos (RF-DET-07); altura y peso van arriba.
class MetadataSection extends StatelessWidget {
  const MetadataSection({super.key, required this.detail});

  final PokemonDetail detail;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final eggGroups = detail.eggGroups.isEmpty
        ? (detail.hasFullDetail ? l10n.none : '-')
        : detail.eggGroups.map((group) => displayName(group.name)).join(', ');
    return DetailSection(
      title: l10n.facts,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Fact(label: l10n.eggGroups, value: eggGroups),
          _Fact(
            label: l10n.games,
            value: detail.versionGroups.isEmpty
                ? '-'
                : '${detail.versionGroups.length}',
          ),
        ],
      ),
    );
  }
}

const detailVersionMenuKey = Key('detail-version-menu');
const detailMoveSortKey = Key('detail-move-sort');

/// Movimientos filtrables y ordenables, en una lista perezosa (RF-DET-05).
/// Por defecto: el juego mas reciente y el metodo level-up.
class MovesSliver extends ConsumerStatefulWidget {
  const MovesSliver({super.key, required this.detail});

  final PokemonDetail detail;

  @override
  ConsumerState<MovesSliver> createState() => _MovesSliverState();
}

class _MovesSliverState extends ConsumerState<MovesSliver> {
  int? _versionGroupId;
  String? _method = 'level-up';
  MoveSort _sort = MoveSort.level;

  @override
  Widget build(BuildContext context) {
    final groups = widget.detail.versionGroups;
    final l10n = context.l10n;
    if (groups.isEmpty) {
      return SliverToBoxAdapter(
        child: DetailSection(
          title: l10n.moves,
          child: Text(l10n.shownAfterDetail),
        ),
      );
    }
    // Si el juego elegido ya no esta (otra forma), vuelve al mas reciente.
    final selected = groups.any((group) => group.id == _versionGroupId)
        ? _versionGroupId!
        : groups.last.id;
    final moves = ref.watch(
      pokemonMovesProvider(
        MoveQuery(
          pokemonId: widget.detail.pokemon.id,
          versionGroupId: selected,
          learnMethod: _method,
          sort: _sort,
        ),
      ),
    );
    final items = moves.value ?? const <PokemonMove>[];
    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: DetailSection(
            title: l10n.moves,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DropdownButton<int>(
                  key: detailVersionMenuKey,
                  isExpanded: true,
                  value: selected,
                  iconEnabledColor: _white,
                  underline: Container(height: 1, color: _whiteAlpha(0.6)),
                  onChanged: (id) => setState(() => _versionGroupId = id),
                  items: [
                    for (final group in groups.reversed)
                      DropdownMenuItem(
                        value: group.id,
                        child: Text(
                          displayName(group.name),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    for (final method in learnMethods)
                      ChoiceChip(
                        label: Text(learnMethodLabel(l10n, method)),
                        selected: _method == method,
                        onSelected: (_) => setState(() => _method = method),
                      ),
                    ChoiceChip(
                      label: Text(l10n.allMethods),
                      selected: _method == null,
                      onSelected: (_) => setState(() => _method = null),
                    ),
                    TextButton.icon(
                      key: detailMoveSortKey,
                      icon: const Icon(Icons.sort),
                      label: Text(
                        _sort == MoveSort.level
                            ? l10n.moveSortLevel
                            : l10n.moveSortName,
                      ),
                      onPressed: () => setState(
                        () => _sort = _sort == MoveSort.level
                            ? MoveSort.name
                            : MoveSort.level,
                      ),
                    ),
                  ],
                ),
                if (moves.hasValue && items.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(l10n.noMoves),
                  ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: SliverList.builder(
            itemCount: items.length,
            itemBuilder: (context, index) {
              final move = items[index];
              final details = [
                if (move.learnMethod == 'level-up') l10n.moveLevel(move.level),
                if (_method == null) learnMethodLabel(l10n, move.learnMethod),
                if (move.type != null) typeLabel(l10n, move.type!),
                if (move.power != null) l10n.movePower(move.power!),
                if (move.accuracy != null) l10n.moveAccuracy(move.accuracy!),
              ];
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: ListTile(
                  dense: true,
                  tileColor: _whiteAlpha(0.12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  title: Text(
                    displayName(move.name),
                    style: const TextStyle(
                      color: _white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    details.join(' · '),
                    style: TextStyle(color: _whiteAlpha(0.85)),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
